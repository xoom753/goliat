class CoursesController < ApplicationController
    before_action :authenticate_user!

    def edit
        @month = params.dig(:date, :month)
        @year = params.dig(:date, :year)
        @activity = Activity.find params[:id]
        @person_activities = @activity.person_activities.where(
            mes: @month,
            anio: @year
        ).includes(person: :person_studentable).sorted
    end

    # adding a participant
    def update
        @person = Person.find(params.require(:person_id))
        @activity = Activity.find(params[:id])
        if @person.present?
            PersonActivity.create!(
                person: @person,
                coursable: @activity,
                mes: params[:month],
                anio: params[:year]
            )
            dni = nil # clean input
        end
        redirect_to action: :edit,
                        dni: dni,
                        date: {
                            month: params[:month],
                            year: params[:year]
                        }
    end

    # removing a participant
    def destroy
        person_activity = PersonActivity.find(
            params.require(:person_activity_id)
        )
        person_activity.destroy
        redirect_to action: :edit,
                    date: {
                        month: params[:month],
                        year: params[:year]
                    }
    end

    def update_person_activity_cargo
        person_activity = PersonActivity.find(
            params.require(:person_activity_id)
        )
        person_activity.update!(cargo: params[:cargo].to_i)
        head :ok
    end
end
