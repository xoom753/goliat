class PersonEjesResumen::DocxRendererService::AllActivitiesRenderer < PersonEjesResumen::DocxRendererService::BaseRenderer
    include PersonEjesResumen::InformeRendererService::ActivitiesFetchable

    attr_reader :kind

    def initialize(person_ejes_resumen:, kind:)
        @kind = kind
        @person_ejes_resumen = person_ejes_resumen
        # @informes_translator_service = PersonEjesResumen::ActivityToHumanRendererService::InformesTranslator.new(
        #     kind: @kind
        # )
    end

    def activities_strs
        all_activities_renderers.map do |activity_renderer|
            PersonEjesResumen::ActivitiesGroupService::SummariseActivityForPeriod.new(
                kind: @kind,
                activities: [ activity_renderer ]
            ).render_string
        end
    end

    private

    def all_activities_renderers
        legacy_activities_renderers + present_activities_renderers
    end

    def legacy_activities_renderers
        legacy_activities.map do |legacy_activity|
            ::PersonEjesResumen::ActivityRendererService::LegacyActivityRenderer.new(
                current_activity: legacy_activity
            )
        end
    end

    def present_activities_renderers
        present_activities.map do |present_activity|
            ::PersonEjesResumen::ActivityRendererService::PresentActivityRenderer.new(
                current_activity: present_activity
            )
        end
    end
end
