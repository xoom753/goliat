class LegacyPersonActivitiesController < ApplicationController
    before_action :authenticate_user!

    def index
        scope = LegacyPersonActivity.sorted_by_date
        if params[:date_from].present? && params[:date_to].present?
            scope = scope.where(
                end_date: params[:date_from]..params[:date_to]
            )
        end
        if params[:activity_group_id].present?
            legacy_activity_groups = ActivityGroup.find(
                params[:activity_group_id]
            ).legacy_activity_groups
            scope = scope.where(
                legacy_activity_group: legacy_activity_groups
            )
        end
        if params[:activity_group_id].present?
            @activities = LegacyActivity.where(
                id: scope.pluck(:legacy_activity_id)
            ).ordered
        end
        if params[:legacy_activity_id].present?
            scope = scope.where(
                legacy_activity_id: params[:legacy_activity_id]
            )
        end
        if params[:nombres_str].present?
            legacy_people = LegacyPerson.where_nombres_like(
                params[:nombres_str]
            )
            scope = scope.where(
                legacy_person: legacy_people
            )
        end
        @legacy_person_activities = scope.page(params[:page]).per(100)
    end

    private

    def filter_enabled?
        [
            :date_from,
            :activity_group_id,
            :legacy_activity_id,
            :nombres_str
        ].any? do |filter_name|
            params[filter_name].present?
        end
    end
    helper_method :filter_enabled?
end
