require "rails_helper"

RSpec.describe UpdatePeoplePabellonesJob, type: :job do
  it "processes pending pavilion updates" do
    task = instance_double(UpdatePeoplePabellonesTask)
    expect(UpdatePeoplePabellonesTask).to receive(:new).and_return(task)
    expect(task).to receive(:call)

    described_class.perform_now
  end
end
