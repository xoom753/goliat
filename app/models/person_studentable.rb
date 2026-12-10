class PersonStudentable < ApplicationRecord
  belongs_to :person

  enum :educacion, {
    escuela: 0,
    colegio: 1,
    universidad: 2
  }

  scope :sorted, -> {
    includes(:person).order(
      "people.pabellon": :asc,
      "people.celda": :asc,
      "people.nombres": :asc
    )
  }
end
