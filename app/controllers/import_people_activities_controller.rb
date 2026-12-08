class ImportPeopleActivitiesController < ApplicationController
    before_action :authenticate_user!

    def create
        activity = Activity.find(params[:activity_id])
        people_activities = params[:people_activities].split("\n")
        people_activities.each do |person_activity|
            nombres, dni, cargo = person_activity.split("\t")
            person = Person.find_by(dni: dni)

            if person.present?
                activity_record = PersonActivity.new(
                    person: person,
                    coursable: activity,
                    mes: params[:date][:month],
                    anio: params[:date][:year]
                )
                # only set cargo if not default
                if cargo =~ /instructor/i
                    activity_record.cargo = :instructor
                end
                if cargo =~ /apoyo/i
                    activity_record.cargo = :apoyo
                end
                if cargo =~ /independiente/i
                    activity_record.cargo = :independiente
                end
                if cargo =~ /responsable/i
                    activity_record.cargo = :responsable
                end
                if cargo =~ /cp/i
                    activity_record.cargo = :cuentapropia
                end
                activity_record.save!
            else
                ImportError.create!(
                    details_object: {
                        nombres: nombres,
                        dni: dni,
                        cargo: cargo,
                        mes: params[:date][:month],
                        anio: params[:date][:year],
                        activity: activity.nombre
                    }
                )
            end
        end
        redirect_to new_import_people_activity_path, notice: "#{people_activities.count} imported!"
    end
end
