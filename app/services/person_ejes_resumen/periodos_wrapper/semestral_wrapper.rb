# Represents one semester period with parsed dates and percentage metadata.
class PersonEjesResumen::PeriodosWrapper::SemestralWrapper < PersonEjesResumen::PeriodosWrapper::GenericWrapper
    attr_reader :semestre_str, :percentage, :dias_count

    # @param kind [Symbol] treatment axis
    # @param start_date [String] start date in day/month/year format
    # @param end_date [String] end date in day/month/year format
    # @param percentage [String] calculated percentage reached in the period
    # @param semestre_str [String] display name for the semester range
    # @param period_percentage [String] target percentage for the semester
    def initialize(
            kind:,
            start_date:,
            end_date:,
            percentage:,
            semestre_str:,
            dias_count:,
            period_percentage:
        )
        @kind = kind
        @start_date = parse_date_str(start_date)
        @end_date = parse_date_str(end_date)
        @percentage = percentage
        @dias_count = dias_count
        @semestre_str = semestre_str
        @period_percentage = period_percentage
        @date_range = @start_date..@end_date
        @activities = []
    end

    def get_permanente_activities
        @permanente_activities ||= grouped_activities_values.select do |grouped_activity|
            grouped_activity.permanente?
        end
    end

    def get_temporal_activities
        @temporal_activities ||= grouped_activities_values.reject do |grouped_activity|
            grouped_activity.permanente?
        end
    end

    private

    ##
    # "02/06/22" => 02/06/2022
    def parse_date_str(date)
        Date.strptime(date, "%d/%m/%y")
    end
end
