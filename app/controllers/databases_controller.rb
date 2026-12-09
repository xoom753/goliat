class DatabasesController < ApplicationController
    before_action :authenticate_user!

    def index
        @old_dumps = Dir["tmp/dbs/*"]
    end

    def create
        filename = Time.zone.now.to_s.parameterize
        output_path = "tmp/dbs/backup-#{current_db}-#{filename}.dump"
        `pg_dump postgres://postgres:password@db/#{current_db} -Fc -f #{output_path}`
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
