# Calculates a capped grade from the duration of summarized period activities.
class PersonEjesResumen::PeriodQualifierService
    REQUIRED_HOURS = 30.0
    MAX_GRADE = 2.0

    # @param period [#group_similar_activities] period providing duration summaries
    def initialize(periodo:, kind: nil)
        @periodo = periodo
        @kind = kind
    end

    def temporal_grade_str
        to_human(temporal_grade)
    end

    def permanente_grade_str
        to_human(permanente_grade)
    end

    def total_grade_str
        to_human(temporal_grade + permanente_grade)
    end

    private

    def to_human(grade)
        grade = grade == grade.to_i ? grade.to_i.to_s : grade.to_s
        grade.sub(".", ",")
    end

    def temporal_grade
        @temporal_grade ||= ::PersonEjesResumen::PeriodQualifierService::TemporalQualifier.new(
            periodo: @periodo
        ).get_grade
    end

    def permanente_grade
        @permanente_grade ||= ::PersonEjesResumen::PeriodQualifierService::PermanenteQualifier.new(
            periodo: @periodo,
            kind: @kind
        ).get_grade
    end
end
