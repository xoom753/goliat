class PersonEjesResumen::PeriodQualifierService::TemporalQualifier < PersonEjesResumen::PeriodQualifierService::CommonQualifier
    def initialize(periodo:)
        @periodo = periodo
        @activities = @periodo.get_temporal_activities
    end

    private

    def max_grade
        2.0
    end

    def required_hours
        30.0
    end
end
