class UserVisitLogsController < ApplicationController
    before_action :authenticate_user!

    def index
        @visits = Ahoy::Visit.all.latest.page(params[:page])
    end
end
