require "rails_helper"

RSpec.describe PersonEjesResumen::DocxRendererService::AllActivitiesRenderer do
  let(:summary) { double("report") }
  subject(:renderer) { described_class.new(person_ejes_resumen: summary, kind: :cultural) }

  describe "#activities_strs" do
    it "returns an empty list when there are no legacy or present activities" do
      allow(renderer).to receive(:legacy_activities).and_return([])
      allow(renderer).to receive(:present_activities).and_return([])

      expect(renderer.activities_strs).to eq([])
    end

    it "renders summaries for both legacy and present activities" do
      legacy_record = double("legacy record")
      present_record = double("present record")
      legacy_renderer = double("legacy renderer")
      present_renderer = double("present renderer")
      legacy_summary = double("legacy summary", render_string: "Legacy activity summary")
      present_summary = double("present summary", render_string: "Present activity summary")

      allow(renderer).to receive(:legacy_activities).and_return([ legacy_record ])
      allow(renderer).to receive(:present_activities).and_return([ present_record ])
      expect(PersonEjesResumen::ActivityRendererService::LegacyActivityRenderer)
        .to receive(:new).with(current_activity: legacy_record).and_return(legacy_renderer)
      expect(PersonEjesResumen::ActivityRendererService::PresentActivityRenderer)
        .to receive(:new).with(current_activity: present_record).and_return(present_renderer)
      expect(PersonEjesResumen::ActivitiesGroupService::SummariseActivityForPeriod)
        .to receive(:new).with(kind: :cultural, activities: [ legacy_renderer ]).and_return(legacy_summary)
      expect(PersonEjesResumen::ActivitiesGroupService::SummariseActivityForPeriod)
        .to receive(:new).with(kind: :cultural, activities: [ present_renderer ]).and_return(present_summary)

      expect(renderer.activities_strs).to eq([
        "Legacy activity summary",
        "Present activity summary"
      ])
    end
  end
end
