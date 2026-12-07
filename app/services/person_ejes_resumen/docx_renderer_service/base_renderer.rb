class PersonEjesResumen::DocxRendererService::BaseRenderer
    attr_accessor :docx

    delegate :header,
             :footer,
             :signature,
             :fecha_entrega,
             :generic_styles,
             to: :generic_docx_renderer

    protected

    def generic_docx_renderer
        @generic_docx_renderer ||= PersonEjesResumen::DocxRendererService::GenericDocxRenderer.new(
            kind: @kind,
            docx: docx
        )
    end
end
