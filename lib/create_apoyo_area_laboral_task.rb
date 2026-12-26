class CreateApoyoAreaLaboralTask
    def initialize(since:, person_name:)
        @since = since
        @person_name = person_name
        @suspended_activities = Date.new(2025, 1, 1)..Date.new(2025, 6, 30)
    end

    def run!
        legacy_person_activities = []
        get_months_list.each do |curr_month|
            puts curr_month.strftime("%B %Y")
            legacy_person_activity = LegacyPersonActivity.new(
                activity_dates: curr_month.strftime("%B %Y"),
                duracion: "160 horas",
                start_date: curr_month.beginning_of_month,
                end_date: curr_month.end_of_month,
                nombres_str: @person_name,
                activity_str: "Apoyo al Eje Laboral",
                activity_group_str: "Laboral"
            )
            legacy_person_activities << legacy_person_activity
            legacy_person_activity.save!
        end
        puts "#{@person_name}: created #{legacy_person_activities.count} legacy activities"
    end

    private

    def get_months_list
        month = @since
        last_month = Date.today
        months_list = []

        while month <= last_month
            unless @suspended_activities.include?(month)
                months_list << month
            end
            month = month >> 1
        end

        months_list
    end
end
