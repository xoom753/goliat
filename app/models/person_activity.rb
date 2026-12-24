class PersonActivity < ApplicationRecord
  belongs_to :person
  belongs_to :coursable, polymorphic: true

  validates :person_id,
            uniqueness: {
              scope: [ :coursable_type, :coursable_id, :mes, :anio, :cargo ]
            }

  scope :oldest_first, -> { order(anio: :asc, mes: :asc) }
  scope :sorted, -> {
    includes(:person).order(
        cargo: :desc,
        "people.pabellon": :asc,
        "people.celda": :asc,
        "people.nombres": :asc
    )
  }

  enum :cargo, {
        estudiante: 0,
        instructor: 1,
        apoyo: 2, # instructor de apoyo
        independiente: 3,
        responsable: 4,
        cuentapropia: 5
    }

    def end_date
        Date.new(anio, mes).end_of_month
    end

    def person_courses_coursed
        @person_courses_coursed ||= person.courses_coursed(
            coursable: coursable,
            mes: mes,
            anio: anio
        )
    end

    def person_duplicate_coursant
        @person_duplicate_coursant ||= person.duplicate_coursant(
            coursable: coursable,
            mes: mes,
            anio: anio
        )
    end
end
