class PersonEjesResumen::DocxRendererService::InformeEjeTratamientoRenderer
    delegate :stringify,
             to: :@informes_translator_service

    def initialize(docx:, person_ejes_resumen:, informes_translator_service:)
        @docx = docx
        @person_ejes_resumen = person_ejes_resumen
        @informes_translator_service = informes_translator_service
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
end
