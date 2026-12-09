require "rails_helper"

RSpec.describe "Databases", type: :request do
  describe "POST /databases" do
    it "passes database and output path as separate pg_dump arguments" do
      malicious_database_name = "db; touch /tmp/should-not-run"
      database_config = ActiveRecord::Base.connection_db_config.configuration_hash
      allow_any_instance_of(DatabasesController).to receive(:current_db).and_return(malicious_database_name)

      expect_any_instance_of(DatabasesController).to receive(:system) do |*arguments|
        expect(arguments.first).to include("PGPASSWORD" => database_config["password"]) if database_config["password"].present?
        expect(arguments).to include("--dbname", malicious_database_name)
        expect(arguments).to include("-f")
        expect(arguments.last).to match(%r{\A#{Regexp.escape(Rails.root.to_s)}/tmp/dbs/backup-.*\.dump\z})
        false
      end

      post databases_path

      expect(response).to have_http_status(:internal_server_error)
    end
  end
end
