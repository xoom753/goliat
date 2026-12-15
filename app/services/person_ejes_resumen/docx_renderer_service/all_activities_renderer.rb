class PersonEjesResumen::DocxRendererService::AllActivitiesRenderer < PersonEjesResumen::DocxRendererService::BaseRenderer
    include PersonEjesResumen::InformeRendererService::ActivitiesFetchable

    attr_reader :kind

    delegate :title,
             :intro,
             :info_table,
             :info_outro,
             :info_summary,
             :encargado_title,
             to: :informe_eje_tratamiento_renderer

    delegate :info_actividades_temporales_list,
             :info_actividades_permanentes_list,
             to: :info_activities_renderer

    def initialize(person_ejes_resumen:, kind:)
        @kind = kind
        @person_ejes_resumen = person_ejes_resumen
        @informes_translator_service = ::PersonEjesResumen::ActivityToHumanRendererService::InformesTranslator.new(
            kind: @kind
        )
    end

    def get_temporal_activities
        all_activities_renderers = present_activities_renderers + legacy_temporal_activities_renderers
        all_activities_renderers.map do |activity_renderer|
            PersonEjesResumen::ActivitiesGroupService::SummariseActivityForPeriod.new(
                kind: @kind,
                activities: [ activity_renderer ]
            )
        end
    end

    private

    def get_permanente_activities
        legacy_permanente_activities_renderers.map do |activity_renderer|
            PersonEjesResumen::ActivitiesGroupService::SummariseActivityForPeriod.new(
                kind: @kind,
                activities: [ activity_renderer ]
            )
        end
    end

    def legacy_activities_renderers
        legacy_activities.map do |legacy_activity|
            ::PersonEjesResumen::ActivityRendererService::LegacyActivityRenderer.new(
                current_activity: legacy_activity
            )
        end
    end

    def legacy_temporal_activities_renderers
        legacy_activities_renderers.reject(&:permanente?)
    end

    def legacy_permanente_activities_renderers
        legacy_activities_renderers.select(&:permanente?)
    end

    def present_activities_renderers
        present_activities.map do |present_activity|
            ::PersonEjesResumen::ActivityRendererService::PresentActivityRenderer.new(
                current_activity: present_activity
            )
        end
    end

    def informe_eje_tratamiento_renderer
        @informe_eje_tratamiento_renderer ||= ::PersonEjesResumen::DocxRendererService::InformeEjeTratamientoRenderer.new(
            docx: docx,
            has_any_activity: has_any_activity?,
            person_ejes_resumen: @person_ejes_resumen,
            informes_translator_service: @informes_translator_service
        )
    end

    def info_activities_renderer
        @info_activities_renderer ||= ::PersonEjesResumen::DocxRendererService::InfoActivitiesRenderer.new(
            docx: docx,
            temporal_activities: get_temporal_activities,
            permanente_activities: get_permanente_activities,
            informes_translator_service: @informes_translator_service
        )
    end

    def has_any_activity?
        legacy_activities_renderers.any? || present_activities_renderers.any?
    end
end
