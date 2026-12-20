class UpdatePeopleUndefinedTask
    def call
        Person.where(
            estado: :indefinido
        ).find_each do |person|
            origin_person = OriginPerson.find_by(dni: person.dni)
            if origin_person.present?
                person.update!(
                    estado: origin_person.situacion_actual
                )
            else
                puts "not found #{person.nombres}"
            end
        end
    end
end
