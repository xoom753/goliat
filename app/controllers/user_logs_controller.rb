class UserLogsController < ApplicationController
    before_action :authenticate_user!
    before_action :require_admin

    def index
        @events = Ahoy::Event.all.includes(:user).latest.page(params[:page])
    end
end
