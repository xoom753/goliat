require "rails_helper"

RSpec.describe PersonEjesResumen::DocxRendererService::AllActivitiesRenderer do
  let(:report) { double("report") }
  subject(:renderer) { described_class.new(person_ejes_resumen: report, kind: :cultural) }

  describe "activity classification" do
    it "keeps permanent legacy activity summaries separate from temporal and present summaries" do
      permanent_record = double("permanent record")
      temporal_record = double("temporal record")
      present_record = double("present record")
      permanent_renderer = double("permanent renderer", permanente?: true)
      temporal_renderer = double("temporal renderer", permanente?: false)
      present_renderer = double("present renderer", permanente?: false)
      permanent_summary = double("permanent summary")
      temporal_summary = double("temporal summary")
      present_summary = double("present summary")

      allow(renderer).to receive(:legacy_activities).and_return([ permanent_record, temporal_record ])
      allow(renderer).to receive(:present_activities).and_return([ present_record ])
      allow(PersonEjesResumen::ActivityRendererService::LegacyActivityRenderer).to receive(:new)
        .with(current_activity: permanent_record).and_return(permanent_renderer)
      allow(PersonEjesResumen::ActivityRendererService::LegacyActivityRenderer).to receive(:new)
        .with(current_activity: temporal_record).and_return(temporal_renderer)
      allow(PersonEjesResumen::ActivityRendererService::PresentActivityRenderer).to receive(:new)
        .with(current_activity: present_record).and_return(present_renderer)
      allow(PersonEjesResumen::ActivitiesGroupService::SummariseActivityForPeriod).to receive(:new)
        .with(kind: :cultural, activities: [ permanent_renderer ]).and_return(permanent_summary)
      allow(PersonEjesResumen::ActivitiesGroupService::SummariseActivityForPeriod).to receive(:new)
        .with(kind: :cultural, activities: [ temporal_renderer ]).and_return(temporal_summary)
      allow(PersonEjesResumen::ActivitiesGroupService::SummariseActivityForPeriod).to receive(:new)
        .with(kind: :cultural, activities: [ present_renderer ]).and_return(present_summary)

      expect(renderer.send(:get_permanente_activities)).to eq([ permanent_summary ])
      expect(renderer.get_temporal_activities).to eq([ present_summary, temporal_summary ])
    end

    it "sets the compliance renderer activity flag from available activity sources" do
      allow(renderer).to receive(:legacy_activities).and_return([])
      allow(renderer).to receive(:present_activities).and_return([ :present ])
      translator = double("translator")
      expected_renderer = double("compliance renderer", info_summary: nil)
      expect(PersonEjesResumen::DocxRendererService::InformeEjeTratamientoRenderer).to receive(:new)
        .with(docx: nil, has_any_activity: true, person_ejes_resumen: report, informes_translator_service: kind_of(Object))
        .and_return(expected_renderer)

      renderer.info_summary
    end

    it "returns false for compliance when both activity sources are empty" do
      allow(renderer).to receive(:legacy_activities).and_return([])
      allow(renderer).to receive(:present_activities).and_return([])
      allow(PersonEjesResumen::DocxRendererService::InformeEjeTratamientoRenderer).to receive(:new) do |**args|
        expect(args[:has_any_activity]).to be(false)
        double(info_summary: nil)
      end

      renderer.info_summary
    end

    it "builds and memoizes the grouped activity-list renderer" do
      temporal = [ double("temporal summary") ]
      permanent = [ double("permanent summary") ]
      allow(renderer).to receive(:get_temporal_activities).and_return(temporal)
      allow(renderer).to receive(:get_permanente_activities).and_return(permanent)
      activity_list_renderer = double("activity list renderer", info_actividades_temporales_list: nil, info_actividades_permanentes_list: nil)
      expect(PersonEjesResumen::DocxRendererService::InfoActivitiesRenderer).to receive(:new)
        .with(docx: nil, temporal_activities: temporal, permanente_activities: permanent, informes_translator_service: kind_of(Object))
        .once.and_return(activity_list_renderer)

      expect(renderer.send(:info_activities_renderer)).to equal(activity_list_renderer)
      expect(renderer.send(:info_activities_renderer)).to equal(activity_list_renderer)
    end
  end
end
