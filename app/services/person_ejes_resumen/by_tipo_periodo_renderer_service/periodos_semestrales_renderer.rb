# Supplies semester-period metadata and activity checks for report fichas.
# @see PersonEjesResumen::ByTipoPeriodoRendererService::GenericPeriodosRenderer
class PersonEjesResumen::ByTipoPeriodoRendererService::PeriodosSemestralesRenderer < PersonEjesResumen::ByTipoPeriodoRendererService::GenericPeriodosRenderer
    delegate :get_permanente_activities,
             to: :@current_periodo

    def get_grades_table_merged_rows_count
        qualy_table_merged_rows_count = get_info_table_merged_rows_count
        qualy_table_merged_rows_count - 1 # because it does not include "temporalidad" row
    end

    def ficha_info_table_bottom_rows
        [
            [
                "Temporalidad".upcase,
                @current_periodo.period_percentage
            ],
            [
                @current_periodo.semestre_str.upcase,
                date_to_str(@current_periodo.start_date),
                date_to_str(@current_periodo.end_date)
            ]
        ]
    end

    def info_actividades_permanentes_list
        @docx.p stringify("common.act_permanente").upcase, bold: true

        activities = get_permanente_activities

        if activities.empty?
            no_registra_actividades_permanentes
        else
            @docx.ol do
                activities.each do |activity|
                    li "#{activity.render_string}."
                end
            end
        end
        @docx.p
    end

    def grades_ficha_bottom_rows
        [
            [
                @current_periodo.semestre_str.upcase,
                date_to_str(@current_periodo.start_date),
                date_to_str(@current_periodo.end_date)
            ]
        ]
    end

    def get_kind_specific_table_header_colspan
        KIND_SPECIFIC_TABLE_HEADER_COLSPAN_BASE
    end

    def get_semestre
        @current_periodo.period_percentage
    end

    def concat_tipo_porcentual_rows!(rows)
      # doing nothing for semestrales
    end

    def get_subtotal_max_grade
        "5"
    end

    def has_any_activity?
        @current_periodo.grouped_activities_values.any?
    end

    protected

    def no_registra_actividades_permanentes
        no_registra_permanente = stringify("common.no_registra_permanente", downcase: true, kind_f: true)
        @docx.ol do
            li no_registra_permanente
        end
    end

    def extra_info_table_merged_rows
        1 # because semestral includes "temporalidad" row
    end
end
