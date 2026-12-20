require "rails_helper"

RSpec.describe "Basic controller endpoints", type: :request do
  it "redirects an unauthenticated user to sign in", unauthenticated: true do
    get import_errors_path

    expect(response).to redirect_to(new_user_session_path)
  end

  describe "GET /import_errors" do
    it "renders the import errors page" do
      get import_errors_path

      expect(response).to have_http_status(:ok)
    end
  end

  describe "GET /legacy_activity_details" do
    it "renders ordered activity details" do
      LegacyActivityDetail.create!(nombre: "Zulu detail")
      LegacyActivityDetail.create!(nombre: "Alpha detail")

      get legacy_activity_details_path

      expect(response).to have_http_status(:ok)
      expect(response.body.index("Alpha detail")).to be < response.body.index("Zulu detail")
    end
  end

  describe "POST /bateria_indicadores" do
    it "stores the uploaded workbook and enqueues it for background processing" do
      Tempfile.create([ "bateria", ".xlsx" ]) do |file|
        file.write("spreadsheet contents")
        file.flush
        upload = Rack::Test::UploadedFile.new(
          file.path,
          "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet",
          original_filename: "bateria.xlsx"
        )
        blob = instance_double(ActiveStorage::Blob)

        expect(ActiveStorage::Blob).to receive(:create_and_upload!).with(hash_including(
          io: an_instance_of(Tempfile),
          filename: "bateria.xlsx",
          content_type: "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet"
        )).and_return(blob)
        expect(ImportBateriaIndicadoresJob).to receive(:perform_later).with(blob)

        post bateria_indicadores_path, params: { bateria_indicadores: { bateria: upload } }

        expect(response).to redirect_to(origin_people_path)
        expect(flash[:notice]).to eq("Batería recibida; se procesará en segundo plano.")
      end
    end
  end

  describe "People students" do
    let(:person) { Person.create!(nombres: "Jane Example", dni: "111", pabellon: "A", celda: "1") }

    it "renders the student listing grouped by education" do
      PersonStudentable.create!(person: person, educacion: :colegio)

      get people_students_path

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Estudiantes", "Jane Example", "Colegio")
    end

    it "creates a student association only when one does not already exist" do
      expect do
        post people_students_path, params: { person_id: person.id }
      end.to change(PersonStudentable, :count).by(1)

      expect(response).to redirect_to(action: :index)

      expect do
        post people_students_path, params: { person_id: person.id }
      end.not_to change(PersonStudentable, :count)
    end

    it "updates the education level" do
      studentable = PersonStudentable.create!(person: person)

      put people_student_path(studentable), params: { educacion: PersonStudentable.educacions.fetch("universidad") }

      expect(studentable.reload.educacion).to eq("universidad")
      expect(response).to redirect_to(action: :index)
    end

    it "updates the student detail and returns success" do
      studentable = PersonStudentable.create!(person: person)

      put update_detalle_people_student_path(studentable), params: { detalle: "Turno nocturno" }

      expect(response).to have_http_status(:ok)
      expect(studentable.reload.detalle).to eq("Turno nocturno")
    end

    it "deletes the student association" do
      studentable = PersonStudentable.create!(person: person)

      expect do
        delete people_student_path(studentable)
      end.to change(PersonStudentable, :count).by(-1)

      expect(response).to redirect_to(action: :index)
    end
  end
end
