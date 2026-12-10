require "rails_helper"

RSpec.describe PersonStudentable, type: :model do
  it "belongs to a person" do
    expect(described_class.reflect_on_association(:person).macro).to eq(:belongs_to)
  end

  it "defines the supported education values" do
    expect(described_class.educacions).to eq(
      "escuela" => 0,
      "colegio" => 1,
      "universidad" => 2
    )
  end

  it "sorts associated students by pavilion, cell, then name" do
    later_name = Person.create!(nombres: "Zoe Example", pabellon: "A", celda: "1")
    later_cell = Person.create!(nombres: "Amy Example", pabellon: "A", celda: "2")
    later_pavilion = Person.create!(nombres: "Ben Example", pabellon: "B", celda: "1")
    earlier_name = Person.create!(nombres: "Alex Example", pabellon: "A", celda: "1")

    records = [
      described_class.create!(person: later_name, educacion: :escuela),
      described_class.create!(person: later_cell, educacion: :colegio),
      described_class.create!(person: later_pavilion, educacion: :universidad),
      described_class.create!(person: earlier_name, educacion: :escuela)
    ]

    expect(described_class.sorted).to eq([
      records[3],
      records[0],
      records[1],
      records[2]
    ])
  end
end
