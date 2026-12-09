class ExtraActivity < ApplicationRecord
    has_many :person_activities, as: :coursable, dependent: :destroy
    has_one :extra_activity_authorization
end
