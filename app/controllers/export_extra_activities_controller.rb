require "json/add/ostruct"

class ExportExtraActivitiesController < ApplicationController
    before_action :authenticate_user!

    before_action :find_extra_activity!, only: [ :autorizacion, :autorizacion_docx ]
    before_action :build_autorizacion!, only: [ :autorizacion, :autorizacion_docx ]
    before_action :autorizacion_renderer_service, only: [ :autorizacion, :autorizacion_docx ]

    def autorizacion
    end

    def autorizacion_docx
        filename_base = "#{@extra_activity.nombre}-#{Date.today}"
        respond_to do |format|
            format.docx {
                headers["Content-Disposition"] = "attachment; filename=\"#{filename_base}.docx\""
            }
        end
    end

    def export
        @extra_activity = ExtraActivity.find params[:id]
        activities = @extra_activity.person_activities.sorted
        filename_base = "#{@extra_activity.nombre}-#{Date.today}"
        @headers = [
            "Nombres",
            "Cédula",
            "Pabellón",
            "Celda",
            "Estado",
            @extra_activity.nombre,
            "Creado: #{@extra_activity.created_at.to_date}",
            "Exportado: #{Time.zone.now}"
        ]
        @rows = activities.map do |activity|
            [
                activity.person.nombres,
                activity.person.dni,
                activity.person.pabellon,
                activity.person.celda,
                activity.person.estado
            ]
        end

        respond_to do |format|
            format.xls do
                response.headers["Content-Disposition"] = "attachment; filename=\"#{filename_base}.xls\""
            end
            format.csv do
                csv_data = CSV.generate(headers: true) do |csv|
                    csv << @headers
                    @rows.each do |row|
                        csv << row
                    end
                end

                send_data csv_data,
                        filename: "#{filename_base}.csv",
                        disposition: :attachment
            end
        end
    end

    private

    def find_extra_activity!
        @extra_activity = ExtraActivity.find(params[:id])
    end

    def build_autorizacion!
        extra_activity_authorization = @extra_activity.extra_activity_authorization || @extra_activity.build_extra_activity_authorization

        @default_autorizacion_params = {
            n_autorizacion: "177-2026",
            fecha_autorizacion: "09 DE DICIEMBRE DE 2026",
            dias_horas: "DESDE HOY MIÉRCOLES 9, JUEVES 10 Y VIERNES 11 DE DICIEMBRE DE 2026,",
            lugar: "EN LA CAPILLA",
            disposiciones_a_cumplir: "Realizar ensayos para la programación de Agasajo Navideño en este Centro."
        }

        autorizacion_params = params[:autorizacion]&.permit(
            @default_autorizacion_params.keys
        )

        @autorizacion = OpenStruct.new(autorizacion_params)

        extra_activity_details_obj = extra_activity_authorization.details_object

        @default_autorizacion_params.each do |key, def_value|
            if @autorizacion.send(key).blank?
                @autorizacion.send(
                    "#{key}=",
                    extra_activity_details_obj[key.to_s].presence || def_value
                )
            end
        end

        if autorizacion_params.present?
            extra_activity_authorization.update!(
                details_object: autorizacion_params.to_hash
            )
        end
    end

    def autorizacion_renderer_service
        @autorizacion_renderer_service = ::PersonActivity::AutorizacionRendererService.new(
            activity: @extra_activity,
            autorizacion: @autorizacion
        )
    end
end
