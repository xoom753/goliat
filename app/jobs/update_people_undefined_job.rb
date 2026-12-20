class UpdatePeopleUndefinedJob < ApplicationJob
  def perform
    UpdatePeopleUndefinedTask.new.call
  end
end
