class PersonActivity::AutorizacionRendererService
    include DocxRenderer::GenericMetadatable

    attr_accessor :docx

    def initialize(activity:, autorizacion:)
        @activity = activity
        @autorizacion = autorizacion
    end

    def generic_styles
        docx.font name: "Arial"

        docx_generic_metadata

        docx.style do
            id "Heading1"
            name "Heading1"
            font "Arial"
            color "000000"
            size 24
            bold true
        end

        docx.style do
            id "TableNormal"
            name "TableNormal"
            font "Arial"
            color "000000"
            size 24
            align :both
        end

        docx.style do
            id "Normal"
            name "Normal"
            font "Arial"
            color "000000"
            size 24
            align :both
            line 240
        end
    end

    def autorizacion_number
        I18n.t(
            "extra_activity_autorizacion.autorizacion_number",
            n_autorizacion: @autorizacion.n_autorizacion.upcase,
            fecha_autorizacion: @autorizacion.fecha_autorizacion.upcase
        )
    end

    def destinatario_lines
        [
            :sres,
            :policia,
            :asp,
            :presente
        ].map do |key|
            I18n.t("extra_activity_autorizacion.#{key}")
        end
    end

    def table_headers
        [
            "No.",
            "Nombres",
            "Cédula",
            "Pabellón"
        ]
    end

    def table_rows
        rows = []
        person_activities.each_with_index do |activity, index|
            rows << [
                index + 1,
                activity.person.nombres,
                activity.person.dni,
                "#{activity.person.pabellon} - #{activity.person.celda}"
            ]
        end
        rows
    end

    private

    def person_activities
        @activity.person_activities.sorted
    end
end
