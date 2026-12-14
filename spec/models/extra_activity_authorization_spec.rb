require "rails_helper"

RSpec.describe ExtraActivityAuthorization, type: :model do
  let(:extra_activity) { ExtraActivity.create!(nombre: "Workshop") }

  it "returns an empty hash when stored details are blank" do
    authorization = described_class.new(extra_activity: extra_activity, details: nil)

    expect(authorization.details_object).to eq({})
  end

  it "loads details from stored YAML and memoizes the parsed value" do
    authorization = described_class.new(extra_activity: extra_activity, details: { "room" => "Main hall" }.to_yaml)

    expect(authorization.details_object).to eq({ "room" => "Main hall" })
    expect(authorization.details_object).to equal(authorization.details_object)
  end

  it "serializes explicitly assigned details_object values before saving" do
    authorization = described_class.new(extra_activity: extra_activity)
    authorization.details_object = { "room" => "Main hall" }
    authorization.save!

    expect(YAML.safe_load(authorization.reload.details)).to eq({ "room" => "Main hall" })
    expect(authorization.reload.details_object).to eq({ "room" => "Main hall" })
  end
end
