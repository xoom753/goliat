class PersonEjesResumen::PeriodQualifierService::PermanenteQualifier < PersonEjesResumen::PeriodQualifierService::CommonQualifier
    def initialize(periodo:, kind:)
        @periodo = periodo
        @kind = kind
        @activities = @periodo.get_permanente_activities
    end

    private

    def max_grade
        if @kind == :educativo
            5.0
        else
            3.0
        end
    end

    def required_hours
        720.0
    end
end
