class UserLogsController < ApplicationController
    before_action :authenticate_user!

    def index
        @events = Ahoy::Event.all.includes(:user).latest.page(params[:page])
    end
end
