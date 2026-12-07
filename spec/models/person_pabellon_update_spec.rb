require "rails_helper"

RSpec.describe PersonPabellonUpdate, type: :model do
  it "persists a person name and pavilion update" do
    update = described_class.create!(nombres: "Casey Example", pabellon: "A-1")

    expect(described_class.find(update.id)).to have_attributes(
      nombres: "Casey Example",
      pabellon: "A-1"
    )
  end

  describe "#set_nombres" do
    it "collapses repeated whitespace in nombres_str before saving" do
      update = described_class.create!(nombres_str: "  ALQUINGA   ALTAMIRANO  MATEO GABRIEL  ")

      expect(update.nombres).to eq("ALQUINGA ALTAMIRANO MATEO GABRIEL")
    end

    it "leaves nombres unchanged when nombres_str is blank" do
      update = described_class.new(nombres: "Casey Example", nombres_str: "  \n ")

      update.save!

      expect(update.nombres).to eq("Casey Example")
    end
  end
end
