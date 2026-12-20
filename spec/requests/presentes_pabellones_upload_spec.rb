require "rails_helper"

RSpec.describe "Presentes pabellones upload", type: :request do
  it "stores the uploaded workbook and enqueues it for background processing" do
    Tempfile.create([ "listado", ".xlsx" ]) do |file|
      file.write("spreadsheet contents")
      file.flush
      upload = Rack::Test::UploadedFile.new(
        file.path,
        "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet",
        original_filename: "listado.xlsx"
      )
      blob = instance_double(ActiveStorage::Blob)

      expect(ActiveStorage::Blob).to receive(:create_and_upload!).with(hash_including(
        io: an_instance_of(Tempfile),
        filename: "listado.xlsx",
        content_type: "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet"
      )).and_return(blob)
      expect(ImportListadoPabellonesJob).to receive(:perform_later).with(blob)
      expect(Roo::Spreadsheet).not_to receive(:open)

      post presentes_pabellones_path, params: { presentes_pabellones: { listado: upload } }

      expect(response).to redirect_to(person_pabellon_updates_path)
      expect(flash[:notice]).to eq("Archivo recibido; se procesará en segundo plano.")
    end
  end
end
