class PersonPabellonUpdatesController < ApplicationController
    before_action :authenticate_user!

    def index
    end

    def create
        people = params[:updates].split("\n")
        people.each do |person|
            nombres, pabellon = person.split("\t")
            PersonPabellonUpdate.create!(
                nombres: nombres,
                pabellon: pabellon
            )
        end
        redirect_to action: :new, notice: "Imported #{people.count} updates!"
    end

    def update
        person_pabellon_update = PersonPabellonUpdate.find(params[:id])
        person_pabellon_update.update!(nombres_str: params.require(:nombres))
        head :ok
    end

    def process_updates
        UpdatePeoplePabellonesJob.perform_later

        redirect_to person_pabellon_updates_path, notice: "Las actualizaciones se están procesando en segundo plano."
    end

    def process_undefined
        UpdatePeopleUndefinedJob.perform_later

        redirect_to person_pabellon_updates_path, notice: "Se están procesando en segundo plano."
    end
end
