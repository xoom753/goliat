class UpdatePeoplePabellonesJob < ApplicationJob
  def perform
    UpdatePeoplePabellonesTask.new.call
  end
end
