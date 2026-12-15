# Supplies percentage-period metadata and activity checks for report fichas.
# @see PersonEjesResumen::ByTipoPeriodoRendererService::GenericPeriodosRenderer
class PersonEjesResumen::ByTipoPeriodoRendererService::PeriodosPorcentualesRenderer < PersonEjesResumen::ByTipoPeriodoRendererService::GenericPeriodosRenderer
    def get_grades_table_merged_rows_count
        get_info_table_merged_rows_count
    end

    def ficha_info_table_bottom_rows
        []
    end

    def info_actividades_permanentes_list
      # no permanentes para porcentuales
    end

    def grades_ficha_bottom_rows
        @periodos.inject([]) do |memo, periodo|
                memo << [
                        "Periodo #{periodo.period_percentage}".upcase,
                        periodo.start_date_str,
                        periodo.end_date_str
                    ]
                memo
            end
    end

    def get_kind_specific_table_header_colspan
        remaining_periods = @periodos.drop(1)
        KIND_SPECIFIC_TABLE_HEADER_COLSPAN_BASE + remaining_periods.length
    end

    def get_semestre
        @periodos.first.period_percentage
    end

    def concat_tipo_porcentual_rows!(table_rows)
        remaining_periods = @periodos.drop(1)
        grades = remaining_periods.map do |remaining_period|
            ::PersonEjesResumen::PeriodQualifierService.new(
                periodo: remaining_period
            ).temporal_grade_str
        end
        table_rows.each_with_index do |row, index|
            if index == 1
                row.concat remaining_periods.map(&:period_percentage)
            # elsif index == 2
            #     # permanente row
            #     row.concat remaining_periods.map {|_| "0" }
            elsif index > 1
                row.concat grades
            end
        end
    end

    def get_subtotal_max_grade
        "2"
    end

    def has_any_activity?
        @periodos.any? { |periodo| periodo.grouped_activities_values.any? }
    end

    protected

    def extra_info_table_merged_rows
        0 # because porcentual does not include "temporalidad" row
    end

    def get_temporal_activities
        # all activities
        @activities_by_periods_renderer_service.grouped_activities.map do |grouped_activities|
            grouped_activities.grouped_activities_values
        end.flatten
    end

    def get_permanente_activities
        # no permanentes para porcentuales
    end
end
