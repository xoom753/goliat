require "rails_helper"

RSpec.describe "User management", type: :request do
  let(:admin_user) { User.create!(username: "manager", password: "manager-password", superadmin: true) }

  before { sign_in admin_user, scope: :user }

  it "blocks user management for non-superadmins" do
    sign_out admin_user
    regular_user = User.create!(username: "regular-user", password: "regular-password", superadmin: false)
    sign_in regular_user, scope: :user

    get users_path

    expect(response).to redirect_to(root_path)
    expect(flash[:alert]).to include("administradores")
  end

  it "blocks non-admins from creating, updating, or deleting users" do
    sign_out admin_user
    regular_user = User.create!(username: "regular-manager", password: "regular-password")
    target = User.create!(username: "staff", password: "staff-password")
    sign_in regular_user, scope: :user

    expect do
      post users_path, params: { user: { username: "created-by-regular", password: "initial-password" } }
    end.not_to change(User, :count)
    expect(response).to redirect_to(root_path)

    patch user_path(target), params: { user: { password: "changed-by-regular" } }
    expect(response).to redirect_to(root_path)
    expect(target.reload.valid_password?("staff-password")).to be(true)

    expect do
      delete user_path(target)
    end.not_to change(User, :count)
    expect(response).to redirect_to(root_path)
  end

  it "blocks activity and visit logs for non-superadmins" do
    sign_out admin_user
    regular_user = User.create!(username: "regular-auditor", password: "regular-password", superadmin: false)
    sign_in regular_user, scope: :user

    get user_logs_path
    expect(response).to redirect_to(root_path)

    get user_visit_logs_path
    expect(response).to redirect_to(root_path)
  end

  it "lists users" do
    target = User.create!(username: "staff", password: "staff-password")

    get users_path

    expect(response).to have_http_status(:ok)
    expect(response.body).to include("manager", "staff", edit_user_path(target))
  end

  it "shows the superadmin tag for superadmin users" do
    target = User.create!(username: "boss", password: "boss-password", superadmin: true)

    get users_path

    expect(response).to have_http_status(:ok)
    expect(response.body).to include("Administrador")

    get edit_user_path(target)
    expect(response).to have_http_status(:ok)
    expect(response.body).to include("checked")
  end

  it "renders the superadmin option on the new and edit forms" do
    target = User.create!(username: "staff", password: "staff-password")

    get new_user_path
    expect(response).to have_http_status(:ok)
    expect(response.body).to include("Administrador")

    get edit_user_path(target)
    expect(response).to have_http_status(:ok)
    expect(response.body).to include("Administrador")
  end

  it "creates a user with a username and password" do
    expect do
      post users_path, params: { user: { username: "new-staff", password: "initial-password" } }
    end.to change(User, :count).by(1)

    created = User.find_by!(username: "new-staff")
    expect(created.valid_password?("initial-password")).to be(true)
    expect(response).to redirect_to(users_path)
  end

  it "creates a superadmin when superadmin is submitted" do
    expect do
      post users_path, params: { user: { username: "boss", password: "boss-password", password_confirmation: "boss-password", superadmin: "1" } }
    end.to change(User, :count).by(1)

    created = User.find_by!(username: "boss")
    expect(created.superadmin).to be(true)
    expect(created.superadmin?).to be(true)
  end

  it "defaults new users to not being superadmin" do
    expect do
      post users_path, params: { user: { username: "plain-staff", password: "initial-password", password_confirmation: "initial-password" } }
    end.to change(User, :count).by(1)

    created = User.find_by!(username: "plain-staff")
    expect(created.superadmin).to be(false)
  end

  it "updates only the password and ignores a submitted username" do
    target = User.create!(username: "staff", password: "old-password")

    patch user_path(target), params: { user: { username: "renamed", password: "new-password" } }

    expect(target.reload.username).to eq("staff")
    expect(target.valid_password?("new-password")).to be(true)
    expect(response).to redirect_to(users_path)
  end

  it "updates the superadmin flag" do
    target = User.create!(username: "staff", password: "old-password")

    patch user_path(target), params: { user: { password: "new-password", password_confirmation: "new-password", superadmin: "1" } }

    expect(target.reload.superadmin).to be(true)
  end

  it "removes the superadmin flag" do
    target = User.create!(username: "boss", password: "old-password", superadmin: true)

    patch user_path(target), params: { user: { password: "new-password", password_confirmation: "new-password", superadmin: "0" } }

    expect(target.reload.superadmin).to be(false)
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
