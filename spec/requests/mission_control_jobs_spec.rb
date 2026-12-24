require "rails_helper"

RSpec.describe "Mission Control Jobs", type: :request do
  it "requires a signed-in user to access the job dashboard", :unauthenticated do
    allow_any_instance_of(ActionDispatch::Request).to receive(:remote_ip).and_return("127.0.0.1")

    get "/jobs"

    expect(response).to redirect_to(new_user_session_path)
  end

  it "blocks regular users from the job dashboard" do
    regular_user = User.create!(username: "regular-job-user", password: "regular-password")
    sign_out :user
    sign_in regular_user, scope: :user

    get "/jobs"

    expect(response).to redirect_to(root_path)
    expect(flash[:alert]).to include("administradores")
  end

  it "allows superadmins to access the job dashboard", :superadmin do
    get "/jobs"

    expect(response).to have_http_status(:ok)
  end
end
