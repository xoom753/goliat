class PersonEjesResumen::DocxRendererService::InformeEjeTratamientoRenderer
    delegate :stringify,
             to: :@informes_translator_service

    delegate :common_table_rows,
             to: :@info_table_renderer

    delegate :info_si_cumple,
             :info_no_cumple,
             to: :summary_renderer

    def initialize(
            docx:,
            has_any_activity:,
            person_ejes_resumen:,
            informes_translator_service:
        )
        @docx = docx
        @has_any_activity = has_any_activity
        @person_ejes_resumen = person_ejes_resumen
        @informes_translator_service = informes_translator_service
        @info_table_renderer = ::PersonEjesResumen::DocxRendererService::InfoTableRenderer.new(
            person_ejes_resumen: @person_ejes_resumen
        )
    end

    def title
        @docx.h1 stringify("common.main_title").upcase, align: :center
        @docx.h1 stringify("common.main_subtitle").upcase, align: :center
        @docx.p
    end

    def intro
        @docx.p stringify("common.main_intro")
        @docx.p
    end

    def info_outro
        @docx.p stringify("common.info_outro_indico")
        @docx.p

        if @person_ejes_resumen.ubicacion.present?
            ubicacion = @person_ejes_resumen.ubicacion
            observacion = stringify("common.info_outro_observacion")
            reside_en = stringify("common.info_outro_reside_en")
            @docx.p do
                text observacion, bold: true
                text " #{reside_en} #{ubicacion}"
            end
        else
            # whitespace
            @docx.p
            @docx.p
        end
        @docx.p
    end

    # Renders the responsible-person label.
    # @return [void]
    def encargado_title
        @docx.p stringify("common.encargado").upcase, bold: true
    end

    def info_table
        @docx.table(common_table_rows) do
            column_widths [ 1200, 2400 ]
            cell_style cols[0], bold: true
            cell_style cells, margins: { top: 10, bottom: 5, left: 0, right: 5 }
        end
        @docx.p
    end

    # Renders the compliance summary based on activity across the relevant periods.
    # @return [void]
    def info_summary
        @docx.p stringify("common.informe_kind").upcase, bold: true
        if @has_any_activity
            info_si_cumple
        else
            info_no_cumple
        end
        @docx.p
    end



    private

    def summary_renderer
        @summary_renderer ||= ::PersonEjesResumen::FichaRendererService::SummaryRenderer.new(
            docx: @docx,
            person_ejes_resumen: @person_ejes_resumen,
            informes_translator_service: @informes_translator_service
        )
    end
end
