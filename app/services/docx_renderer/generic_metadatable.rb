module DocxRenderer::GenericMetadatable
    def docx_generic_metadata
        docx.page_size do
            # A4
            width   11900
            height  16840
        end
    end

    def header
        docx.header do
            img "vendor/images/gdec.png", width: 120, height: 50, align: :left
            img "vendor/images/snai.png", width: 310, height: 85, align: :right
        end
    end

    def footer
        docx.footer do
            img "vendor/images/snaifoot.png", width: 218, height: 69
        end
    end
end
