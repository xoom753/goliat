require "rails_helper"

RSpec.describe Ahoy::Event, type: :model do
  it "belongs to a visit and optionally to a user" do
    expect(described_class.reflect_on_association(:visit).macro).to eq(:belongs_to)
    user_association = described_class.reflect_on_association(:user)
    expect(user_association.macro).to eq(:belongs_to)
    expect(user_association.options[:optional]).to be(true)
  end

  it "returns events newest first from the latest scope" do
    visit = Ahoy::Visit.create!(visit_token: SecureRandom.uuid)
    older = described_class.create!(visit: visit, name: "older", time: 1.day.ago)
    newer = described_class.create!(visit: visit, name: "newer", time: Time.current)

    expect(described_class.latest).to eq([ newer, older ])
  end
end

RSpec.describe Ahoy::Visit, type: :model do
  it "has many events and optionally belongs to a user" do
    expect(described_class.reflect_on_association(:events).macro).to eq(:has_many)
    user_association = described_class.reflect_on_association(:user)
    expect(user_association.macro).to eq(:belongs_to)
    expect(user_association.options[:optional]).to be(true)
  end

  it "returns visits newest first from the latest scope" do
    older = described_class.create!(visit_token: SecureRandom.uuid, started_at: 1.day.ago)
    newer = described_class.create!(visit_token: SecureRandom.uuid, started_at: Time.current)

    expect(described_class.latest).to eq([ newer, older ])
  end

  describe "user agent helpers" do
    it "recognizes the Goliat desktop agent and extracts its version" do
      visit = described_class.new(user_agent: "Mozilla/5.0 goliat-desktop/1.2.3")

      expect(visit.user_agent_goliat?).to be_truthy
      expect(visit.goliat_desktop_version).to eq("1.2.3")
    end

    it "does not recognize a different user agent as Goliat desktop" do
      visit = described_class.new(user_agent: "Mozilla/5.0")

      expect(visit.user_agent_goliat?).to be_nil
    end
  end
end
