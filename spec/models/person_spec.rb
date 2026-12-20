require "rails_helper"

RSpec.describe Person, type: :model do
  it "normalizes DNI whitespace while preserving missing DNI values" do
    person = described_class.new(nombres: "Casey Example", dni: nil)
    expect(person.dni).to be_nil

    person.dni = "  123  "
    expect(person.dni).to eq("123")
  end

  it "has many person activities" do
    expect(described_class.reflect_on_association(:person_activities).macro).to eq(:has_many)
  end

  it "has the supported estado values" do
    expect(described_class.estados).to include("presente" => 0, "libre" => 1, "indefinido" => 2)
  end

  it "exposes the enum predicate and setter behavior" do
    person = described_class.new(nombres: "Casey Example", estado: :libre)

    expect(person.libre?).to be(true)
    expect { person.presente! }.to change { person.estado }.from("libre").to("presente")
  end

  describe ".from_pabellones" do
    it "returns people whose pavilion contains the requested string" do
      matching = create_test_person(nombres: "Matching", pabellon: "CELDA_A_12")
      create_test_person(nombres: "Other", pabellon: "CELDA_B_3")

      expect(described_class.from_pabellones("CELDA_A")).to contain_exactly(matching)
    end
  end

  describe ".from_san_jose and .not_from_san_jose" do
    it "selects San Jose pavilions and excludes them from the inverse scope" do
      san_jose = described_class.create!(nombres: "San Jose resident", pabellon: "San_Jose 1")
      san_jose_2 = described_class.create!(nombres: "San Jose 2 resident", pabellon: "San_José 1")
      other = described_class.create!(nombres: "Other resident", pabellon: "CELDA_A_12")

      expect(described_class.from_san_jose).to contain_exactly(
        san_jose,
        san_jose_2
      )
      expect(described_class.not_from_san_jose).to contain_exactly(other)
    end
  end
end
