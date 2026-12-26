class LegacyActivity < ApplicationRecord
    has_many :legacy_person_activities

    scope :ordered, -> { order(nombre: :asc) }
    scope :by_permanente, ->(status) { where(permanente: status) }
end
