require "rails_helper"

RSpec.describe "Mission Control Jobs", type: :request do
  it "requires a signed-in user to access the job dashboard", :unauthenticated do
    allow_any_instance_of(ActionDispatch::Request).to receive(:remote_ip).and_return("127.0.0.1")

    get "/jobs"

    expect(response).to redirect_to(new_user_session_path)
  end
end
