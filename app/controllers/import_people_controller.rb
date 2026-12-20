class ImportPeopleController < ApplicationController
    before_action :authenticate_user!

    def create
        people = params[:people].to_s.split("\n").filter_map do |person|
            person.strip.presence
        end
        people.each do |person|
            pabellon, nombres, dni = person.split("\t").map { |field| field.to_s.strip }
            Person.create!(
                pabellon: pabellon,
                nombres: nombres,
                dni: dni
            )
        end
        label = people.count == 1 ? "person" : "people"
        redirect_to new_import_person_path, notice: "Imported #{people.count} #{label}!"
    end
end
