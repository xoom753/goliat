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
        listado_params = params.expect(presentes_pabellones: :listado)
        xlsx = Roo::Spreadsheet.open(listado_params[:listado].path, extension: :xlsx)
        ImportListadoPabellonesTask.new(xlsx).import!
        redirect_to person_pabellon_updates_path, notice: "Importado"
    end
end
