class ExtraActivitiesController < ApplicationController
    before_action :authenticate_user!
    before_action :find_extra_activity, only: [
        :edit,
        :update,
        :update_name,
        :archive,
        :unarchive
    ]

    def index
        @extra_activities = ExtraActivity.all
        if params[:status] == "archivo"
            @extra_activities = @extra_activities.where(archivado: true)
        else
            @extra_activities = @extra_activities.where(archivado: false)
        end
        @extra_activities = @extra_activities.page(params[:page])
    end

    def create
        next_id = ExtraActivity.count + 1
        extra_activity = ExtraActivity.create!(
            nombre: "Nueva Actividad extra #{next_id}"
        )
        redirect_to action: :edit, id: extra_activity.id
    end

    def edit
        @person_activities = @extra_activity.person_activities.sorted
    end

    # adding a participant
    def update
        @person = Person.find(params.require(:person_id))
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
        @extra_activity.update!(nombre: params.require(:nombre))
        redirect_to action: :edit
    end

    def archive
        @extra_activity.update!(archivado: true)
        redirect_to action: :index
    end

    def unarchive
        @extra_activity.update!(archivado: false)
        redirect_to action: :index
    end

    # removing a participant
    def destroy
        person_activity = PersonActivity.find(
            params.require(:person_activity_id)
        )
        person_activity.destroy
        redirect_to action: :edit
    end

    private

    def find_extra_activity
        @extra_activity = ExtraActivity.find params[:id]
    end
end
