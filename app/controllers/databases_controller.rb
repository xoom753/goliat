class DatabasesController < ApplicationController
    before_action :authenticate_user!

    def index
        @old_dumps = Dir["tmp/dbs/*"]
    end

    def create
        filename = Time.zone.now.to_s.parameterize
        output_path = "tmp/dbs/backup-#{current_db}-#{filename}.dump"
        database_config = ActiveRecord::Base.connection_db_config.configuration_hash
        database_env = database_config["password"].present? ? { "PGPASSWORD" => database_config["password"] } : {}
        dump_succeeded = system(
            database_env,
            "pg_dump",
            "--host", database_config["host"],
            "--username", database_config["username"],
            "--dbname", current_db,
            "-Fc",
            "-f", Rails.root.join(output_path).to_s
        )
        unless dump_succeeded
            return head :internal_server_error
        end
        send_file(
            Rails.root.join(output_path),
            disposition: :inline
        )
    end

    def clear_dumps
        Dir["tmp/dbs/*"].each do |f|
            File.delete(f)
        end
        redirect_to action: :index
    end

    private

    def current_db
        Rails.configuration.database_configuration[Rails.env]["database"]
    end
    helper_method :current_db
end
