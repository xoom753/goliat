class DatabasesController < ApplicationController
    before_action :authenticate_user!
    before_action :require_superadmin

    def index
        @old_dumps = Dir["tmp/dbs/*"]
    end

    def create
        filename = Time.zone.now.to_s.parameterize
        output_path = "tmp/dbs/backup-#{current_db}-#{filename}.dump"
        dump_succeeded = system(
            "pg_dump",
            "postgres://postgres:password@db/#{current_db}",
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
        if Rails.env.production?
            Rails.configuration.database_configuration[Rails.env]["primary"]["database"]
        else
            Rails.configuration.database_configuration[Rails.env]["database"]
        end
    end
    helper_method :current_db
end
