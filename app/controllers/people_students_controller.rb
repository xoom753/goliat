class PeopleStudentsController < ApplicationController
    before_action :authenticate_user!
    before_action :find_person_studentable, only: [ :update, :update_detalle, :destroy ]

    def index
        people_studentables = PersonStudentable.all.sorted
        @grouped_studentables = people_studentables.inject({}) do |memo, studentable|
            memo[studentable.educacion] ||= []
            memo[studentable.educacion] << studentable
            memo
        end
    end

    def create
        person = Person.find(params[:person_id])
        if person.person_studentable.blank?
            PersonStudentable.create!(person: person)
        end
        redirect_to action: :index
    end

    def update
        @person_studentable.update!(
            educacion: params[:educacion].to_i
        )
        redirect_to action: :index
    end

    def update_detalle
        person_studentable_params = params.permit(:detalle)
        @person_studentable.update!(
            person_studentable_params
        )
        head :ok
    end

    def destroy
        @person_studentable.destroy
        redirect_to action: :index
    end

    private

    def find_person_studentable
        @person_studentable = PersonStudentable.find(params[:id])
    end
end
