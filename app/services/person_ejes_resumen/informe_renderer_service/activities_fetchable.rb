module PersonEjesResumen::InformeRendererService::ActivitiesFetchable
    private

    def legacy_activities
        PersonEjesResumen::ActivitiesFetcherService::LegacyActivitiesFetcher.new(
            kind: @kind,
            person_ejes_resumen: @person_ejes_resumen
        ).activities
    end

    def present_activities
        PersonEjesResumen::ActivitiesFetcherService::PresentActivitiesFetcher.new(
            kind: @kind,
            person_ejes_resumen: @person_ejes_resumen
        ).activities
    end
end
