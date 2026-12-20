class BateriaIndicadoresController < ApplicationController
    before_action :authenticate_user!

    def new
    end

    def create
        uploaded_file = params.expect(bateria_indicadores: :bateria)[:bateria]
        uploaded_file.tempfile.rewind
        blob = ActiveStorage::Blob.create_and_upload!(
            io: uploaded_file.tempfile,
            filename: uploaded_file.original_filename,
            content_type: uploaded_file.content_type
        )
        ImportBateriaIndicadoresJob.perform_later(blob)
        redirect_to origin_people_path, notice: "Batería recibida; se procesará en segundo plano."
    end
end
