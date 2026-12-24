require "rails_helper"

RSpec.describe User, type: :model do
  describe "validations" do
    it "allows a unique username" do
      user = described_class.new(username: "operator", password: "secure-password")

      expect(user).to be_valid
    end

    it "requires usernames to be unique regardless of case" do
      described_class.create!(username: "operator", password: "secure-password")
      duplicate = described_class.new(username: "Operator", password: "another-password")

      expect(duplicate).not_to be_valid
      expect(duplicate.errors[:username]).to be_present
    end
  end

  describe "database authentication" do
    it "authenticates with the configured password" do
      user = described_class.create!(username: "operator", password: "secure-password")

      expect(user.valid_password?("secure-password")).to be(true)
      expect(user.valid_password?("incorrect-password")).to be(false)
    end
  end

  describe "superadmin" do
    it "defaults to false" do
      user = described_class.new(username: "operator", password: "secure-password")

      expect(user.superadmin).to be(false)
    end

    it "can be set to true" do
      user = described_class.create!(username: "operator", password: "secure-password", superadmin: true)

      expect(user.reload.superadmin).to be(true)
      expect(user.superadmin?).to be(true)
      expect(user.admin?).to be(true)
    end
  end
end
