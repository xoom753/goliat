class ImportPeopleController < ApplicationController
    before_action :authenticate_user!

    def create
        people = params[:people].split("\n")
        people.each do |person|
            pabellon, nombres, dni = person.split("\t")
            Person.create!(
                pabellon: pabellon,
                nombres: nombres,
                dni: dni
            )
        end
        redirect_to new_import_person_path, notice: "Imported #{people.count} people!"
    end
end
