require "rails_helper"

RSpec.describe "Uncovered controller endpoints", type: :request do
  describe "GET /databases", :superadmin do
    it "lists available dump files and database context" do
      allow(Dir).to receive(:[]).with("tmp/dbs/*").and_return([ "tmp/dbs/old.dump" ])

      get databases_path

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("old.dump", Rails.env, "goliat_test")
    end
  end

  describe "POST /databases", :superadmin do
    it "sends a successful dump file as an inline download" do
      allow_any_instance_of(DatabasesController).to receive(:current_db).and_return("coverage_test")
      allow_any_instance_of(DatabasesController).to receive(:system) do |_controller, *arguments|
        FileUtils.mkdir_p(Rails.root.join("tmp/dbs"))
        File.write(arguments.last, "dump")
        true
      end

      post databases_path

      expect(response).to have_http_status(:ok)
      expect(response.headers["Content-Disposition"]).to include("inline")
    ensure
      Dir.glob(Rails.root.join("tmp/dbs/backup-coverage_test-*.dump")).each { |path| File.delete(path) }
    end
  end

  describe "POST /databases/clear_dumps", :superadmin do
    it "deletes existing dump files and redirects to the listing" do
      dump_directory = Rails.root.join("tmp/dbs")
      FileUtils.mkdir_p(dump_directory)
      dump_file = dump_directory.join("spec-clear-dumps.dump")
      File.write(dump_file, "test dump")

      post clear_dumps_databases_path

      expect(response).to redirect_to(action: :index)
      expect(File).not_to exist(dump_file)
    ensure
      File.delete(dump_file) if dump_file&.exist?
    end
  end

  describe "user activity logs", :superadmin do
    it "renders event logs with user associations" do
      user = User.create!(username: "activity-log-user", password: "test-password")
      visit = Ahoy::Visit.create!(visit_token: SecureRandom.uuid, user: user)
      Ahoy::Event.create!(visit: visit, user: user, name: "page_view", time: Time.current, properties: { path: "/" })

      get user_logs_path

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("page_view", user.username)
    end

    it "renders visit logs and identifies Goliat desktop user agents" do
      Ahoy::Visit.create!(
        visit_token: SecureRandom.uuid,
        user_agent: "Mozilla/5.0 goliat-desktop/1.2.3",
        started_at: Time.current,
        ip: "127.0.0.1"
      )

      get user_visit_logs_path

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Registros de Visitas", "Goliat", "1.2.3")
    end
  end

  describe "GET /export_all_activities_person_ejes_resumenes/:id/all_activities" do
    let(:report) do
      PersonEjesResumen.create!(nombres: "Casey Example", dni: "123", tipo_porcentual: true)
    end

    it "sets a named DOCX attachment and builds the all-activities renderer" do
      renderer = double
      %i[generic_styles header footer title intro info_table info_summary info_actividades_permanentes_list info_actividades_temporales_list info_outro signature encargado_title fecha_entrega].each do |method|
        allow(renderer).to receive(method)
      end
      allow(renderer).to receive(:docx=)
      expect(PersonEjesResumen::DocxRendererService::AllActivitiesRenderer).to receive(:new)
        .with(kind: "cultural", person_ejes_resumen: report).and_return(renderer)

      get all_activities_export_all_activities_person_ejes_resumen_path(report, kind: "cultural", format: :docx)

      expect(response).to have_http_status(:ok)
      expect(response.headers["Content-Disposition"]).to include("Todas-Actividades-Cultural-Casey Example.docx")
    end
  end

  describe "GET /export_all_activities_person_ejes_resumenes/:id/all_certificates" do
    let(:report) do
      PersonEjesResumen.create!(nombres: "Casey Example", dni: "123", tipo_porcentual: true)
    end

    it "provides all temporal certificates and assigns a named DOCX attachment" do
      renderer = double(get_temporal_activities: [])
      allow(renderer).to receive(:docx=)
      allow(renderer).to receive(:generic_styles)
      allow(renderer).to receive(:header)
      allow(renderer).to receive(:footer)
      expect(PersonEjesResumen::DocxRendererService::AllActivitiesRenderer).to receive(:new)
        .with(kind: "cultural", person_ejes_resumen: report).and_return(renderer)

      get all_certificates_export_all_activities_person_ejes_resumen_path(report, kind: "cultural", format: :docx)

      expect(response).to have_http_status(:ok)
      expect(response.headers["Content-Disposition"]).to include("Certificados-Todas-Actividades-cultural-Casey Example.docx")
    end
  end
end
