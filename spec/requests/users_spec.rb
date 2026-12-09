require "rails_helper"

RSpec.describe "User management", type: :request do
  let(:admin_user) { User.create!(username: "manager", password: "manager-password") }

  before { sign_in admin_user }

  it "lists users" do
    target = User.create!(username: "staff", password: "staff-password")

    get users_path

    expect(response).to have_http_status(:ok)
    expect(response.body).to include("manager", "staff", edit_user_path(target))
  end

  it "creates a user with a username and password" do
    expect do
      post users_path, params: { user: { username: "new-staff", password: "initial-password" } }
    end.to change(User, :count).by(1)

    created = User.find_by!(username: "new-staff")
    expect(created.valid_password?("initial-password")).to be(true)
    expect(response).to redirect_to(users_path)
  end

  it "updates only the password and ignores a submitted username" do
    target = User.create!(username: "staff", password: "old-password")

    patch user_path(target), params: { user: { username: "renamed", password: "new-password" } }

    expect(target.reload.username).to eq("staff")
    expect(target.valid_password?("new-password")).to be(true)
    expect(response).to redirect_to(users_path)
  end

  it "does not delete the currently signed-in user" do
    expect do
      delete user_path(admin_user)
    end.not_to change(User, :count)

    expect(response).to redirect_to(users_path)
    expect(flash[:alert]).to be_present
  end

  it "allows deleting another user" do
    target = User.create!(username: "staff", password: "staff-password")

    expect do
      delete user_path(target)
    end.to change(User, :count).by(-1)

    expect(response).to redirect_to(users_path)
  end

  it "requires a nonblank password on update" do
    target = User.create!(username: "staff", password: "old-password")

    patch user_path(target), params: { user: { password: "" } }

    expect(response).to have_http_status(:unprocessable_content)
    expect(target.reload.valid_password?("old-password")).to be(true)
  end
end
