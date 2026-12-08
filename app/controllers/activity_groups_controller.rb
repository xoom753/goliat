class ActivityGroupsController < ApplicationController
    before_action :authenticate_user!

    def index
        @activity_groups = ActivityGroup.all
    end
end
