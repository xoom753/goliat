class PersonEjesResumen::DocxRendererService::InfoActivitiesRenderer
    delegate :stringify,
             to: :@informes_translator_service

    def initialize(
            docx:,
            temporal_activities:,
            permanente_activities:,
            informes_translator_service:
        )
        @docx = docx
        @temporal_activities = temporal_activities
        @permanente_activities = permanente_activities
        @informes_translator_service = informes_translator_service
    end

    def info_actividades_permanentes_list
        @docx.p stringify("common.act_permanente").upcase, bold: true

        activities = @permanente_activities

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

    # Renders the temporal activity list or its empty-state message.
    # @return [void]
    def info_actividades_temporales_list
        @docx.p stringify("common.act_temporal").upcase, bold: true

        activities = @temporal_activities

        if activities.empty?
            no_registra_actividades_temporales
        else
            @docx.ol do
                activities.each do |activity|
                    li "#{activity.render_string}."
                end
            end
        end
        @docx.p
    end

    private

    def no_registra_actividades_permanentes
        no_registra_permanente = stringify("common.no_registra_permanente", downcase: true, kind_f: true)
        @docx.ol do
            li no_registra_permanente
        end
    end

    def no_registra_actividades_temporales
        no_registra_temporal = stringify("common.no_registra_temporal", downcase: true, kind_f: true)
        @docx.ol do
            li no_registra_temporal
        end
    end
end
