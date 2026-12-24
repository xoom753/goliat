class UserVisitLogsController < ApplicationController
    before_action :authenticate_user!
    before_action :require_admin

    def index
        @visits = Ahoy::Visit.all.latest.page(params[:page])
    end
end
