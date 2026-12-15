# Provides shared page layout, branding, signature, and delivery-date sections.
class PersonEjesResumen::DocxRendererService::GenericDocxRenderer
    include ::DocxRenderer::GenericMetadatable

    attr_reader :docx

    delegate :date_to_str,
             to: PersonEjesResumen

    # @param kind [Symbol] treatment axis selecting the signature credentials
    # @param docx [Object] document receiving report layout and content
    def initialize(kind:, docx:)
        @kind = kind
        @docx = docx
    end

    # Configures document-wide fonts, page dimensions, margins, and styles.
    # @return [void]
    def generic_styles
        docx.font name: "Calibri (Cuerpo)"

        docx_generic_metadata

        docx.page_margins do
            left    1300
            right   720
            top     720
            bottom  720
        end

        docx.style do
            id "Heading1"
            name "Heading1"
            font "Calibri (Cuerpo)"
            color "000000"
            size 20
            bold true
        end

        docx.style do
            id "Normal"
            name "Normal"
            font "Calibri (Cuerpo)"
            color "000000"
            size 20
            align :both
            line 240
        end

        docx.style do
            id "TableNormal"
            name "TableNormal"
            font "Calibri (Cuerpo)"
            color "000000"
            size 20
            align :both
        end
    end

    # Renders the closing and selects the signer by treatment axis.
    # @return [void]
    def signature
        docx.p "Atentamente,"

        docx.p
        docx.p
        docx.p
        docx.p
        docx.p

        ##
        # todo
        # should this go to its own class?
        if @kind.to_s == "educativo"
            docx.p Rails.application.credentials.report_signed_by_educativo
        elsif @kind.to_s == "social"
            docx.p Rails.application.credentials.report_signed_by_social
        else
            docx.p Rails.application.credentials.report_signed_by_cultural
        end
    end

    def fecha_entrega
        docx.p "Fecha de entrega: #{date_to_str(Date.today)}"
    end
end
