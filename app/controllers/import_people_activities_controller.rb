class ImportPeopleActivitiesController < ApplicationController
    before_action :authenticate_user!

    def create
        activity = Activity.find(params[:activity_id])
        people_activities = params[:people_activities].to_s.split("\n").filter_map do |person_activity|
            person_activity.strip.presence
        end.uniq
        imported_count = 0
        people_activities.each do |person_activity|
            nombres, dni, cargo = person_activity.split("\t").map { |field| field.to_s.strip }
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
                normalized_cargo = cargo.to_s.downcase
                if normalized_cargo == "cp" || normalized_cargo.include?("cuenta propia")
                    activity_record.cargo = :cuentapropia
                end
                unique_record = PersonActivity.find_or_create_by(
                    person: activity_record.person,
                    coursable: activity_record.coursable,
                    mes: activity_record.mes,
                    anio: activity_record.anio,
                    cargo: activity_record.cargo
                )
                imported_count += 1 if unique_record.previously_new_record?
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
        redirect_to new_import_people_activity_path, notice: "#{imported_count} imported!"
    end
end
