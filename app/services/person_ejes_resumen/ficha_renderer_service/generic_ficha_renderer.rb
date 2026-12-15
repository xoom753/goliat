# Shares report data access and table-row construction across ficha renderers.
class PersonEjesResumen::FichaRendererService::GenericFichaRenderer
    attr_reader :docx

    delegate :stringify,
             to: :@informes_translator_service

    delegate :tipo_porcentual?,
             to: :@person_ejes_resumen

    delegate :periodos,
             to: :@periodos_renderer_service

    delegate :get_kind_specific_table_header_colspan,
             :has_any_activity?,
             to: :by_tipo_periodo_renderer

    delegate :encargado_title,
             to: :informe_eje_tratamiento_renderer

    delegate :common_table_rows,
             to: :@info_table_renderer

    # @param docx [Object] document being rendered
    # @param kind [Symbol] treatment axis
    # @param person_ejes_resumen [PersonEjesResumen] report data
    # @param informes_translator_service [Object] report translation adapter
    # @param periodos_renderer_service [Object] period provider
    # @param activities_by_periods_renderer_service [Object] grouped activity provider
    # @param index [Integer] current period index
    def initialize(
        docx:,
        kind:,
        person_ejes_resumen:,
        informes_translator_service:,
        periodos_renderer_service:,
        activities_by_periods_renderer_service:,
        index:
    )
        @docx = docx
        @kind = kind
        @index = index
        @person_ejes_resumen = person_ejes_resumen
        @informes_translator_service = informes_translator_service
        @periodos_renderer_service = periodos_renderer_service
        @activities_by_periods_renderer_service = activities_by_periods_renderer_service
        @info_table_renderer = ::PersonEjesResumen::DocxRendererService::InfoTableRenderer.new(
            person_ejes_resumen: @person_ejes_resumen
        )
    end

    protected

    def informe_eje_tratamiento_renderer
        @informe_eje_tratamiento_renderer ||= ::PersonEjesResumen::DocxRendererService::InformeEjeTratamientoRenderer.new(
            docx: docx,
            person_ejes_resumen: @person_ejes_resumen,
            informes_translator_service: @informes_translator_service,
            has_any_activity: has_any_activity?
        )
    end

    def current_periodo
        @periodos_renderer_service.periodos.fetch(@index)
    end

    def specific_renderer
        @specific_renderer ||= "::PersonEjesResumen::SpecificFichaRendererService::Fichas#{@kind.to_s.titleize}Renderer".constantize.new(
            docx: @docx,
            current_periodo: current_periodo,
            person_ejes_resumen: @person_ejes_resumen,
            periodos_renderer_service: @periodos_renderer_service,
            by_tipo_periodo_renderer: by_tipo_periodo_renderer
        )
    end

    def summary_renderer
        @summary_renderer ||= ::PersonEjesResumen::FichaRendererService::SummaryRenderer.new(
            docx: docx,
            person_ejes_resumen: @person_ejes_resumen,
            informes_translator_service: @informes_translator_service
        )
    end

    def by_tipo_periodo_renderer
        return @by_tipo_periodo_renderer if @by_tipo_periodo_renderer

        tipo_str = tipo_porcentual? ? "Porcentuales" : "Semestrales"
        @by_tipo_periodo_renderer =
            "::PersonEjesResumen::ByTipoPeriodoRendererService::Periodos#{tipo_str}Renderer".constantize.new(
                docx: @docx,
                periodos: periodos,
                current_periodo: current_periodo,
                person_ejes_resumen: @person_ejes_resumen,
                informes_translator_service: @informes_translator_service,
                activities_by_periods_renderer_service: @activities_by_periods_renderer_service
            )
        @by_tipo_periodo_renderer
    end
end
