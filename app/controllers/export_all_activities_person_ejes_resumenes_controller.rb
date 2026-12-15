class ExportAllActivitiesPersonEjesResumenesController < ApplicationController
    before_action :authenticate_user!

    before_action :find_person_ejes_resumen, only: [
        :all_activities,
        :all_certificates
    ]
    before_action :informe_renderer_service, only: [
        :all_activities,
        :all_certificates
    ]

    def all_activities
        filename = "Todas-Actividades-#{params[:kind].titleize}-#{@person_ejes_resumen.nombres}.docx"
        headers["Content-Disposition"] = "attachment; filename=\"#{filename}\""
    end

    def all_certificates
        @activities = @informe_renderer_service.get_temporal_activities
        render "export_person_ejes_resumenes/certificados"
        filename = "Certificados-Todas-Actividades-#{params[:kind]}-#{@person_ejes_resumen.nombres}.docx"
        headers["Content-Disposition"] = "attachment; filename=\"#{filename}\""
    end

    private

    def find_person_ejes_resumen
        @person_ejes_resumen = PersonEjesResumen.find(params[:id])
    end

    def informe_renderer_service
        @informe_renderer_service = ::PersonEjesResumen::DocxRendererService::AllActivitiesRenderer.new(
            kind: params[:kind],
            person_ejes_resumen: @person_ejes_resumen
        )
    end
end
