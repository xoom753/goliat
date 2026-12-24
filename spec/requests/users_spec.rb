require "rails_helper"

RSpec.describe "User management", type: :request do
  let(:admin_user) { User.create!(username: "manager", password: "manager-password", admin: true) }

  before { sign_in admin_user, scope: :user }


  it "blocks user management for non-admins" do
    sign_out admin_user
    regular_user = User.create!(username: "regular-user", password: "regular-password", admin: false)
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

  it "blocks activity and visit logs for non-admins" do
    sign_out admin_user
    regular_user = User.create!(username: "regular-auditor", password: "regular-password", admin: false)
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

  it "shows the admin tag for admin users" do
    target = User.create!(username: "boss", password: "boss-password", admin: true)

    get users_path

    expect(response).to have_http_status(:ok)
    expect(response.body).to include("Administrador")

    get edit_user_path(target)
    expect(response).to have_http_status(:ok)
    expect(response.body).to include("checked")
  end

  it "offers an explicit admin-role option on create and edit forms" do
    target = User.create!(username: "staff", password: "staff-password")

    get new_user_path
    expect(response).to have_http_status(:ok)
    expect(response.body).to include("user[create_admin]", "Crear esta cuenta como administradora")
    expect(response.body).not_to include("user[admin]")

    get edit_user_path(target)
    expect(response).to have_http_status(:ok)
    expect(response.body).to include("user[create_admin]", "Dar permisos de administrador")
    expect(response.body).not_to include("user[admin]")
  end

  it "creates a user with a username and password" do
    expect do
      post users_path, params: { user: { username: "new-staff", password: "initial-password" } }
    end.to change(User, :count).by(1)

    created = User.find_by!(username: "new-staff")
    expect(created.valid_password?("initial-password")).to be(true)
    expect(response).to redirect_to(users_path)
  end

  it "creates an administrator when the explicit create-as-admin option is selected" do
    post users_path, params: {
      user: {
        username: "created-admin",
        password: "admin-password",
        password_confirmation: "admin-password",
        create_admin: "1"
      }
    }

    created = User.find_by!(username: "created-admin")
    expect(created).to be_admin
    expect(response).to redirect_to(users_path)
  end

  it "ignores a forged admin mass-assignment parameter" do
    post users_path, params: {
      user: {
        username: "forged-admin",
        password: "admin-password",
        password_confirmation: "admin-password",
        admin: "1"
      }
    }

    expect(User.find_by!(username: "forged-admin")).not_to be_admin
  end

  it "defaults new users to not being admin" do
    expect do
      post users_path, params: { user: { username: "plain-staff", password: "initial-password", password_confirmation: "initial-password" } }
    end.to change(User, :count).by(1)

    created = User.find_by!(username: "plain-staff")
    expect(created.admin).to be(false)
  end

  it "updates only the password and ignores a submitted username" do
    target = User.create!(username: "staff", password: "old-password")

    patch user_path(target), params: { user: { username: "renamed", password: "new-password" } }

    expect(target.reload.username).to eq("staff")
    expect(target.valid_password?("new-password")).to be(true)
    expect(response).to redirect_to(users_path)
  end

  it "promotes a user when an admin selects the explicit role option" do
    target = User.create!(username: "staff", password: "old-password", admin: false)

    patch user_path(target), params: { user: { password: "new-password", password_confirmation: "new-password", create_admin: "1" } }

    expect(target.reload).to be_admin
    expect(target.valid_password?("new-password")).to be(true)
    expect(response).to redirect_to(users_path)
  end

  it "demotes a user when an admin clears the explicit role option" do
    target = User.create!(username: "staff-admin", password: "old-password", admin: true)

    patch user_path(target), params: { user: { password: "new-password", password_confirmation: "new-password", create_admin: "0" } }

    expect(target.reload).not_to be_admin
    expect(response).to redirect_to(users_path)
  end

  it "ignores a forged admin mass-assignment parameter on update" do
    target = User.create!(username: "staff", password: "old-password", admin: false)

    patch user_path(target), params: { user: { password: "new-password", password_confirmation: "new-password", admin: "1" } }

    expect(target.reload).not_to be_admin
    expect(target.valid_password?("new-password")).to be(true)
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
