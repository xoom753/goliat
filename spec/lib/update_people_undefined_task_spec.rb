require "rails_helper"

RSpec.describe UpdatePeopleUndefinedTask do
  describe "#call" do
    it "updates indefinido people to the origin person's current situation" do
      person = Person.create!(nombres: "CASEY EXAMPLE", dni: "123", estado: :indefinido)
      OriginPerson.create!(dni: "123", situacion_actual: :libre)

      expect { described_class.new.call }.to change {
        person.reload.estado
      }.from("indefinido").to("libre")
    end

    it "prints a message and keeps indefinido people without an origin match" do
      missing = Person.create!(nombres: "MISSING PERSON", dni: "999", estado: :indefinido)
      Person.create!(nombres: "OTHER PERSON", dni: "456", estado: :presente)

      expect { described_class.new.call }.to output(/not found MISSING PERSON/).to_stdout

      expect(missing.reload.estado).to eq("indefinido")
      expect(Person.find_by!(nombres: "OTHER PERSON").estado).to eq("presente")
    end

    it "does not touch people whose estado is not indefinido" do
      person = Person.create!(nombres: "OTHER PERSON", dni: "456", estado: :presente)
      OriginPerson.create!(dni: "456", situacion_actual: :libre)

      expect { described_class.new.call }.not_to change { person.reload.estado }

      expect(person.reload.estado).to eq("presente")
    end
  end
end
