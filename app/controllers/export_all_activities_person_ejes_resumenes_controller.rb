class ExportAllActivitiesPersonEjesResumenesController < ApplicationController
    before_action :authenticate_user!

    before_action :find_person_ejes_resumen, only: [
        :all_activities,
        :all_certificates
    ]

    def all_activities
        @informe_renderer_service = ::PersonEjesResumen::DocxRendererService::AllActivitiesRenderer.new(
            kind: params[:kind],
            person_ejes_resumen: @person_ejes_resumen
        )
        filename = "Todas-Actividades-#{params[:kind].titleize}-#{@person_ejes_resumen.nombres}.docx"
        headers["Content-Disposition"] = "attachment; filename=\"#{filename}\""
    end

    def all_certificates
        renderer = ::PersonEjesResumen::DocxRendererService::AllActivitiesRenderer.new(
            kind: params[:kind],
            person_ejes_resumen: @person_ejes_resumen
        )
        @activities = renderer.summarised_activities
        render "export_person_ejes_resumenes/certificados"
        filename = "Certificados-Todas-Actividades-#{params[:kind]}-#{@person_ejes_resumen.nombres}.docx"
        headers["Content-Disposition"] = "attachment; filename=\"#{filename}\""
    end

    private

    def find_person_ejes_resumen
        @person_ejes_resumen = PersonEjesResumen.find(params[:id])
    end
end
