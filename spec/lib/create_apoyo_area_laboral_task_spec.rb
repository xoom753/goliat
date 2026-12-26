require "rails_helper"

RSpec.describe CreateApoyoAreaLaboralTask do
  describe "#run!" do
    it "creates monthly Laboral support activities and skips suspended months" do
      since = Date.new(2025, 1, 1)
      today = Date.new(2025, 9, 15)
      task = described_class.new(since: since, person_name: "Casey Example")

      allow(Date).to receive(:today).and_return(today)

      expect do
        expect { task.run! }.to output(/created 3 legacy activities/).to_stdout
      end.to change(LegacyPersonActivity, :count).by(3)

      activities = LegacyPersonActivity.order(:start_date)
      expect(activities.map(&:start_date)).to eq([
        Date.new(2025, 7, 1),
        Date.new(2025, 8, 1),
        Date.new(2025, 9, 1)
      ])
      expect(activities.map(&:end_date)).to eq([
        Date.new(2025, 7, 31),
        Date.new(2025, 8, 31),
        Date.new(2025, 9, 30)
      ])
      expect(activities.map(&:activity_dates)).to eq([ "July 2025", "August 2025", "September 2025" ])
      expect(activities).to all(have_attributes(duracion: "160 horas"))
      expect(activities.map { |activity| activity.legacy_activity_group.nombre }.uniq).to eq([ "Laboral" ])
      expect(activities.map { |activity| activity.legacy_activity.nombre }.uniq).to eq([ "Apoyo al Eje Laboral" ])
      expect(activities.map { |activity| activity.legacy_person.nombres }.uniq).to eq([ "Casey Example" ])
    end

    it "creates no activities when the starting month is after today" do
      task = described_class.new(since: Date.new(2025, 10, 1), person_name: "Casey Example")

      allow(Date).to receive(:today).and_return(Date.new(2025, 9, 15))

      expect do
        expect { task.run! }.to output(/created 0 legacy activities/).to_stdout
      end.not_to change(LegacyPersonActivity, :count)
    end
  end
end
