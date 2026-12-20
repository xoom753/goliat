require "rails_helper"

RSpec.describe UpdatePeopleUndefinedJob, type: :job do
  it "processes pending undefined people" do
    task = instance_double(UpdatePeopleUndefinedTask)
    expect(UpdatePeopleUndefinedTask).to receive(:new).and_return(task)
    expect(task).to receive(:call)

    described_class.perform_now
  end
end
