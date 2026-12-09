class ExtraActivitiesController < ApplicationController
    before_action :authenticate_user!

    def index
        @extra_activities = ExtraActivity.all
    end

    def create
        next_id = ExtraActivity.count + 1
        extra_activity = ExtraActivity.create!(
            nombre: "Nueva Actividad extra #{next_id}"
        )
        redirect_to action: :edit, id: extra_activity.id
    end

    def edit
        @extra_activity = ExtraActivity.find params[:id]
        @person_activities = @extra_activity.person_activities.sorted
    end

    # adding a participant
    def update
        @person = Person.find(params.require(:person_id))
        @extra_activity = ExtraActivity.find(params[:id])
        if @person.present?
            PersonActivity.create!(
                person: @person,
                coursable: @extra_activity,
                mes: Date.today.month,
                anio: Date.today.year
            )
            dni = nil # clean input
        end
        redirect_to action: :edit,
                        dni: dni,
                        month: params[:month],
                        year: params[:year]
    end

    def update_name
        @extra_activity = ExtraActivity.find params[:id]
        @extra_activity.update!(nombre: params.require(:nombre))
        redirect_to action: :edit
    end

    # removing a participant
    def destroy
        person_activity = PersonActivity.find(
            params.require(:person_activity_id)
        )
        person_activity.destroy
        redirect_to action: :edit
    end
end
