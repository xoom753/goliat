class PersonEjesResumen::PeriodQualifierService::CommonQualifier
    # Calculates a grade from zero to the configured maximum and formats decimals with a comma.
    # @return [String] localized numeric grade
    def get_grade
        grade = (activities_h.to_f * max_grade) / required_hours
        if grade > max_grade
            grade = max_grade
        else
            grade = grade.round(2)
        end
        grade
    end

    protected

    def activities_h
        @activities.inject(0) do |memo, activities_renderer|
            memo + activities_renderer.duracion_i
        end
    end
end
