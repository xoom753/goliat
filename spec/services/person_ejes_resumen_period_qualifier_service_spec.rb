require "rails_helper"

RSpec.describe PersonEjesResumen::PeriodQualifierService do
  def qualifier_for(*durations)
    activities = durations.each_with_index.map do |duration, index|
      double("activity #{index}", duracion_i: duration, permanente?: false)
    end
    period = double(get_temporal_activities: activities, get_permanente_activities: [])
    described_class.new(periodo: period, kind: :cultural)
  end

  it "returns zero when there are no grouped activities" do
    expect(qualifier_for.temporal_grade_str).to eq("0")
  end

  it "calculates the grade from the sum of grouped activity hours" do
    expect(qualifier_for(6, 9).temporal_grade_str).to eq("1")
  end

  it "formats a fractional grade with a decimal comma and two decimals" do
    expect(qualifier_for(7).temporal_grade_str).to eq("0,47")
  end

  it "caps grades at the maximum when hours exceed the requirement" do
    expect(qualifier_for(45).temporal_grade_str).to eq("2")
  end

  it "returns the maximum grade at the required hours" do
    expect(qualifier_for(30).temporal_grade_str).to eq("2")
  end
end
