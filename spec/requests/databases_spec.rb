require "rails_helper"

RSpec.describe "Databases", type: :request do
  it "blocks database access for regular users" do
    regular_user = User.create!(username: "regular-db-user", password: "regular-password")
    sign_out :user
    sign_in regular_user, scope: :user

    get databases_path

    expect(response).to redirect_to(root_path)
    expect(flash[:alert]).to include("administradores")
  end

  describe "POST /databases" do
    it "passes database and output path as separate pg_dump arguments", :superadmin do
      malicious_database_name = "db; touch /tmp/should-not-run"
      allow_any_instance_of(DatabasesController).to receive(:current_db).and_return(malicious_database_name)

      expect_any_instance_of(DatabasesController).to receive(:system) do |_controller, *arguments|
        expect(arguments.first).to eq("pg_dump")
        expect(arguments[1]).to end_with("/#{malicious_database_name}")
        expect(arguments[1]).to eq("postgres://postgres:password@db/#{malicious_database_name}")
        expect(arguments.length).to eq(5)
        expect(arguments).to include("-Fc", "-f")
        expect(arguments.last).to match(%r{\A#{Regexp.escape(Rails.root.to_s)}/tmp/dbs/backup-.*\.dump\z})
        false
      end

      post databases_path

      expect(response).to have_http_status(:internal_server_error)
    end
  end
end
