require "rails_helper"

RSpec.describe "Export extra activity authorizations", type: :request do
  let(:activity) { ExtraActivity.create!(nombre: "Workshop") }

  describe "GET /export_extra_activities/:id/autorizacion" do
    it "renders default authorization details and the participant table" do
      person = Person.create!(nombres: "Jane Example", dni: "123", pabellon: "A-1", celda: "12")
      PersonActivity.create!(person: person, coursable: activity, mes: 3, anio: 2024)

      get autorizacion_export_extra_activity_path(activity)

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Autorización para salida")
      expect(response.body).to include("177-2026", "Jane Example", "123", "A-1 - 12")
    end

    it "loads previously saved authorization details" do
      activity.create_extra_activity_authorization!(details_object: {
        "n_autorizacion" => "A-99",
        "fecha_autorizacion" => "01 DE ENERO DE 2027",
        "lugar" => "EN EL PATIO"
      })

      get autorizacion_export_extra_activity_path(activity)

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("A-99", "01 DE ENERO DE 2027", "EN EL PATIO")
    end
  end

  describe "POST /export_extra_activities/:id/autorizacion" do
    it "persists submitted authorization details and renders the preview" do
      post autorizacion_export_extra_activity_path(activity), params: {
        autorizacion: {
          n_autorizacion: "A-101",
          fecha_autorizacion: "10 DE ENERO DE 2027",
          dias_horas: "LUNES 11 DE ENERO",
          lugar: "EN EL AUDITORIO",
          disposiciones_a_cumplir: "Presentarse puntualmente."
        }
      }

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("A-101", "EN EL AUDITORIO", "Presentarse puntualmente.")
      saved_details = activity.reload.extra_activity_authorization.details_object
      expect(saved_details).to include(
        "n_autorizacion" => "A-101",
        "fecha_autorizacion" => "10 DE ENERO DE 2027",
        "dias_horas" => "LUNES 11 DE ENERO",
        "lugar" => "EN EL AUDITORIO",
        "disposiciones_a_cumplir" => "Presentarse puntualmente."
      )
    end
  end
end
