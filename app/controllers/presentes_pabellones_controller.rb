class PresentesPabellonesController < ApplicationController
    before_action :authenticate_user!

    def index
        people = Person.where(
            estado: :presente
        ).order(
            pabellon: :asc,
            celda: :asc,
            nombres: :asc
        )

        if params[:pabellon].present?
            people = people.where(pabellon: params[:pabellon])
        end

        @pabellones_list = Person.where(
            estado: :presente
        ).distinct.pluck(:pabellon).sort

        @people_by_pabellon = people.inject({}) do |memo, person|
            memo[person.pabellon] ||= []
            memo[person.pabellon] << person
            memo
        end
    end

    def new
    end

    def create
        uploaded_file = params.expect(presentes_pabellones: :listado)[:listado]
        uploaded_file.tempfile.rewind
        blob = ActiveStorage::Blob.create_and_upload!(
            io: uploaded_file.tempfile,
            filename: uploaded_file.original_filename,
            content_type: uploaded_file.content_type
        )
        ImportListadoPabellonesJob.perform_later(blob)
        redirect_to person_pabellon_updates_path, notice: "Archivo recibido; se procesará en segundo plano."
    end
end
