class LegacyActivitiesController < ApplicationController
    before_action :authenticate_user!

    def index
        @legacy_activities = LegacyActivity.all

        if params[:s].present? && params[:s].length > 2
            @legacy_activities = @legacy_activities.where(
                "nombre ILIKE ?",
                "%#{params[:s].strip}%"
            )
        end

        if params[:status].present? && params[:status] == "temporal"
            @legacy_activities = @legacy_activities.by_permanente(false)
        elsif params[:status].present? && params[:status] == "permanente"
            @legacy_activities = @legacy_activities.by_permanente(true)
        end

        @legacy_activities = @legacy_activities.ordered.page(params[:page]).per(50)
    end

    def update
        legacy_activity_params = params.expect(legacy_activity: :permanente)
        legacy_activity = LegacyActivity.find(params[:id])
        legacy_activity.update!(legacy_activity_params)
        redirect_back fallback_location: legacy_activities_path
    end
end
