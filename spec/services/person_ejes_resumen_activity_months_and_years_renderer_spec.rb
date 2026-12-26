require "rails_helper"

RSpec.describe PersonEjesResumen::ActivityToHumanRendererService::ActivityMonthsAndYearsRenderer do
  describe "#meses_y_anios_str" do
    it "formats a single month and optionally uppercases the month" do
      renderer = described_class.new(by_months: { Date.new(2024, 1, 31) => :activity })

      expect(renderer.meses_y_anios_str).to eq("enero de 2024")
      expect(renderer.meses_y_anios_str(upcase: true)).to eq("ENERO de 2024")
    end

    it "joins multiple months in one year with y" do
      renderer = described_class.new(by_months: {
        Date.new(2024, 1, 31) => :jan,
        Date.new(2024, 3, 31) => :mar
      })

      expect(renderer.meses_y_anios_str).to eq("enero y marzo de 2024")
    end

    it "includes each year when months span multiple calendar years" do
      renderer = described_class.new(by_months: {
        Date.new(2024, 2, 29) => :feb,
        Date.new(2023, 11, 30) => :nov,
        Date.new(2024, 1, 31) => :jan
      })

      expect(renderer.meses_y_anios_str).to eq("noviembre de 2023, enero de 2024 y febrero de 2024")
    end

    it "formats the same month name separately when it appears in different years" do
      renderer = described_class.new(by_months: {
        Date.new(2023, 1, 31) => :jan_2023,
        Date.new(2024, 1, 31) => :jan_2024
      })

      expect(renderer.meses_y_anios_str).to eq("enero de 2023 y enero de 2024")
    end

    it "uppercases each month in a range spanning years" do
      renderer = described_class.new(by_months: {
        Date.new(2023, 11, 30) => :nov,
        Date.new(2024, 1, 31) => :jan
      })

      expect(renderer.meses_y_anios_str(upcase: true)).to eq("NOVIEMBRE de 2023 y ENERO de 2024")
    end

    it "formats several months in the same year with commas and a final y" do
      renderer = described_class.new(by_months: {
        Date.new(2024, 1, 31) => :jan,
        Date.new(2024, 3, 31) => :mar,
        Date.new(2024, 5, 31) => :may
      })

      expect(renderer.meses_y_anios_str).to eq("enero, marzo y mayo de 2024")
      expect(renderer.meses_y_anios_str(upcase: true)).to eq("ENERO, MARZO y MAYO de 2024")
    end

    it "handles multiple dates within one month without producing an empty month segment" do
      renderer = described_class.new(by_months: {
        Date.new(2024, 2, 5) => :early_feb,
        Date.new(2024, 2, 25) => :late_feb
      })

      expect(renderer.meses_y_anios_str).to eq("febrero de 2024")
    end

    it "sorts the months chronologically regardless of hash insertion order" do
      renderer = described_class.new(by_months: {
        Date.new(2024, 3, 31) => :mar,
        Date.new(2024, 1, 31) => :jan,
        Date.new(2024, 2, 29) => :feb
      })

      expect(renderer.meses_y_anios_str).to eq("enero, febrero y marzo de 2024")
    end

    describe "when a month appears more than once" do
      it {
        renderer = described_class.new(by_months: {
          Date.new(2024, 1, 31) => :jan,
          Date.new(2024, 2, 12) => :feb,
          Date.new(2024, 2, 15) => :feb,
          Date.new(2024, 2, 22) => :feb
        })

        expect(renderer.meses_y_anios_str).to eq("enero y febrero de 2024")
      }

      it {
        renderer = described_class.new(by_months: {
          Date.new(2024, 1, 31) => :jan,
          Date.new(2024, 2, 12) => :feb,
          Date.new(2024, 2, 15) => :feb,
          Date.new(2024, 2, 22) => :feb,
          Date.new(2024, 3, 22) => :feb,
        })

        expect(renderer.meses_y_anios_str).to eq("enero, febrero y marzo de 2024")
      }
    end
  end
end
