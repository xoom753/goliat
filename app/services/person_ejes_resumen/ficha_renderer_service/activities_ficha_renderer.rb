# Renders report identity, activity, and compliance information for one period.
class PersonEjesResumen::FichaRendererService::ActivitiesFichaRenderer < PersonEjesResumen::FichaRendererService::GenericFichaRenderer
    delegate :ficha_info_table_bottom_rows,
             :get_info_table_merged_rows_count,
             :info_actividades_temporales_list,
             :info_actividades_permanentes_list,
             :get_semestre,
             to: :by_tipo_periodo_renderer

    delegate :title,
             :intro,
             :info_outro,
             :info_summary,
             to: :informe_eje_tratamiento_renderer

    def info_table
        info_table_merged_rows_count = get_info_table_merged_rows_count

        docx.table(
            common_table_rows + ficha_info_table_bottom_rows
        ) do
            cell_style cols[0], bold: true
            0.upto(info_table_merged_rows_count).each do |row_n|
                cell_style rows[row_n][1], colspan: 2
            end
            cell_style cells, margins: { top: 10, bottom: 5, left: 100, right: 5 }
        end
        docx.p
    end

    # Renders permanent and temporal activity sections.
    # @return [void]
    def info_actividades_list
        info_actividades_permanentes_list
        info_actividades_temporales_list
    end
end
