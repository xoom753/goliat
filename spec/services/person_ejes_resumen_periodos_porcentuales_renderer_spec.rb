require "rails_helper"

RSpec.describe PersonEjesResumen::ByTipoPeriodoRendererService::PeriodosPorcentualesRenderer do
  let(:docx) { double }
  let(:first_period) do
    double(
      period_percentage: "20%",
      start_date_str: "01/01/2024",
      end_date_str: "30/06/2024",
      activities: [],
      grouped_activities_values: [],
      get_temporal_activities: [],
      get_permanente_activities: []
    )
  end
  let(:second_period) do
    grouped_values = later_activities.map { double(permanente?: false, duracion_i: 30) }
    double(
      period_percentage: "40%",
      start_date_str: "01/07/2024",
      end_date_str: "31/12/2024",
      activities: later_activities,
      grouped_activities_values: grouped_values,
      get_temporal_activities: grouped_values.map { double(render_string: "Certificate", duracion_i: 30, permanente?: false) },
      get_permanente_activities: []
    )
  end
  let(:periods) { [ first_period, second_period ] }
  let(:later_activities) { [] }
  let(:summary) do
    double(
      several_delitos?: false,
      fecha_traslado: nil,
      fechas_ingresos_y_egresos: nil,
      delitos_array: [ "Robo" ]
    )
  end
  let(:translator) { double(stringify: "Texto traducido") }
  let(:activity_renderer) { double(render_string: "Certificado") }
  let(:activities_renderer) { double(grouped_activities: grouped_activities) }
  let(:grouped_activities) { [] }
  subject(:renderer) do
    described_class.new(
      docx: docx,
      periodos: periods,
      current_periodo: first_period,
      person_ejes_resumen: summary,
      informes_translator_service: translator,
      activities_by_periods_renderer_service: activities_renderer
    )
  end

  describe "#has_any_activity?" do
    it "returns false when every percentage period has no activities" do
      expect(renderer.has_any_activity?).to be(false)
    end

    it "returns true when a later percentage period has activities" do
      allow(second_period).to receive(:grouped_activities_values).and_return([ double(permanente?: false, duracion_i: 30) ])

      expect(renderer.has_any_activity?).to be(true)
    end
  end

  it "builds percentage bottom rows and merges information rows without semester temporalidad" do
    expect(renderer.ficha_info_table_bottom_rows).to eq([])
    expect(renderer.grades_ficha_bottom_rows).to eq([
      [ "PERIODO 20%", "01/01/2024", "30/06/2024" ],
      [ "PERIODO 40%", "01/07/2024", "31/12/2024" ]
    ])
    expect(renderer.get_info_table_merged_rows_count).to eq(4)
    expect(renderer.get_grades_table_merged_rows_count).to eq(4)
    expect(renderer.get_kind_specific_table_header_colspan).to eq(5)
    expect(renderer.get_semestre).to eq("20%")
    expect(renderer.get_subtotal_max_grade).to eq("2")
  end

  it "includes additional ingreso and egreso rows in merged-row counts" do
    allow(summary).to receive(:fechas_ingresos_y_egresos).and_return("Ingreso: 01/01/20\nEgreso: 02/01/20")
    allow(summary).to receive(:fechas_ingresos_y_egresos_array).and_return([ "Ingreso: 01/01/20", "Egreso: 02/01/20" ])

    expect(renderer.get_info_table_merged_rows_count).to eq(5)
    expect(renderer.get_grades_table_merged_rows_count).to eq(5)
  end

  it "handles a single percentage period and appends zero for later empty periods" do
    single_period_renderer = described_class.new(
      docx: docx,
      periodos: [ first_period ],
      current_periodo: first_period,
      person_ejes_resumen: summary,
      informes_translator_service: translator,
      activities_by_periods_renderer_service: activities_renderer
    )
    expect(single_period_renderer.get_kind_specific_table_header_colspan).to eq(4)
    expect(single_period_renderer.get_semestre).to eq("20%")
    expect(single_period_renderer.get_subtotal_max_grade).to eq("2")

    rows = [ [ "Axis" ], [ "Header", "20%" ], [ "Temporal", "2" ] ]
    renderer.concat_tipo_porcentual_rows!(rows)

    expect(rows[1]).to eq([ "Header", "20%", "40%" ])
    expect(rows[2]).to eq([ "Temporal", "2", "0" ])
  end

  it "appends later percentage headings and scores based on later-period activities" do
    allow(second_period).to receive(:activities).and_return([ :activity ])
    later_summary = double(permanente?: false, duracion_i: 30)
    allow(second_period).to receive(:grouped_activities_values).and_return([ later_summary ])
    allow(second_period).to receive(:get_temporal_activities).and_return([ later_summary ])
    rows = [ [ "Axis" ], [ "Header", "20%" ], [ "Permanent", "0" ], [ "Temporal", "2" ], [ "Subtotal", "2" ] ]

    renderer.concat_tipo_porcentual_rows!(rows)

    expect(rows[1]).to eq([ "Header", "20%", "40%" ])
    expect(rows[2].last).to eq("2")
    expect(rows[3].last).to eq("2")
    expect(rows[4].last).to eq("2")
  end

  it "flattens grouped activities for rendering when groups contain records" do
    activity = double(render_string: "Grouped certificate")
    group_with_activities = double(grouped_activities_values: [ activity ])
    empty_group = double(grouped_activities_values: [])
    allow(activities_renderer).to receive(:grouped_activities).and_return([ group_with_activities, empty_group ])
    allow(docx).to receive(:p)
    allow(docx).to receive(:ol) { |&block| renderer.instance_exec(&block) }
    expect(renderer).to receive(:li).with("Grouped certificate.")

    renderer.info_actividades_temporales_list
  end

  it "does not add a permanent activities list in percentage mode" do
    expect(docx).not_to receive(:p)

    renderer.info_actividades_permanentes_list
  end

  it "renders an empty temporal notice when there are no activities" do
    allow(docx).to receive(:p)
    allow(docx).to receive(:ol) { |&block| renderer.instance_exec(&block) }
    expect(renderer).to receive(:li).with("Texto traducido")

    renderer.info_actividades_temporales_list
  end

  it "renders certificates for grouped activities" do
    allow(activities_renderer).to receive(:grouped_activities).and_return(
      [ double(grouped_activities_values: [ activity_renderer ]) ]
    )
    allow(docx).to receive(:p)
    allow(docx).to receive(:ol) { |&block| renderer.instance_exec(&block) }
    expect(renderer).to receive(:li).with("Certificado.")

    renderer.info_actividades_temporales_list
  end
end
