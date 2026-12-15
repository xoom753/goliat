require "rails_helper"

RSpec.describe PersonEjesResumen::PeriodosWrapper::GenericWrapper do
  describe "#include?" do
    it "includes boundary dates and excludes dates outside its range" do
      wrapper = PersonEjesResumen::PeriodosWrapper::PorcentualWrapper.new(
        kind: :cultural,
        start_date: "01/01/2024",
        end_date: "31/03/2024",
        period_percentage: "20%"
      )

      expect(wrapper.include?(Date.new(2024, 1, 1))).to be(true)
      expect(wrapper.include?(Date.new(2024, 3, 31))).to be(true)
      expect(wrapper.include?(Date.new(2024, 4, 1))).to be(false)
    end
  end

  describe "#append and #activities" do
    it "groups appended activities by activity name" do
      wrapper = PersonEjesResumen::PeriodosWrapper::PorcentualWrapper.new(
        kind: :cultural,
        start_date: "01/01/2024",
        end_date: "31/03/2024",
        period_percentage: "20%"
      )
      first = double(activity_nombre: "Weaving", activity_human_name_d: "weaving", activity_detail_str: "", end_date: Date.new(2024, 1, 31), duracion_i: 2, permanente?: false)
      repeated = double(activity_nombre: "Weaving", activity_human_name_d: "weaving", activity_detail_str: "", end_date: Date.new(2024, 2, 29), duracion_i: 3, permanente?: false)
      other = double(activity_nombre: "Painting", activity_human_name_d: "painting", activity_detail_str: "", end_date: Date.new(2024, 3, 31), duracion_i: 4, permanente?: true)

      wrapper.append(first)
      wrapper.append(repeated)
      wrapper.append(other)

      expect(wrapper.grouped_activities_values.map(&:activity_str)).to contain_exactly("Weaving", "Painting")
      expect(wrapper.grouped_activities_values.find { |activity| activity.activity_str == "Weaving" }.duracion_str).to eq("5 horas")
    end
  end

  it "separates permanent and temporal grouped summaries for semester periods" do
    wrapper = PersonEjesResumen::PeriodosWrapper::SemestralWrapper.new(
      kind: :cultural,
      start_date: "01/01/24",
      end_date: "30/06/24",
      percentage: "20%",
      semestre_str: "Primer semestre",
      dias_count: "181",
      period_percentage: "20%"
    )
    permanent_activity = double(activity_human_name_d: "workshop", actividad_kind: "curso", actividad_str: "Workshop", activity_detail_str: "", end_date: Date.new(2024, 1, 31), duracion_i: 4, permanente?: true)
    temporal_activity = double(activity_human_name_d: "course", actividad_kind: "curso", actividad_str: "Course", activity_detail_str: "", end_date: Date.new(2024, 2, 29), duracion_i: 5, permanente?: false)
    wrapper.append(permanent_activity)
    wrapper.append(temporal_activity)

    expect(wrapper.get_permanente_activities.map(&:permanente?)).to eq([ true ])
    expect(wrapper.get_temporal_activities.map(&:permanente?)).to eq([ false ])
  end

  it "formats wrapper dates for display" do
    wrapper = PersonEjesResumen::PeriodosWrapper::PorcentualWrapper.new(
      kind: :cultural,
      start_date: "02/01/2024",
      end_date: "31/03/2024",
      period_percentage: "20%"
    )

    expect(wrapper.start_date_str).to eq("02/01/2024")
    expect(wrapper.end_date_str).to eq("31/03/2024")
  end
end
