require "rails_helper"

RSpec.describe "Dashboard people", type: :feature do
  let!(:cultural_group) { create_test_activity_group(name: "Eje Cultural") }
  let!(:sports_group) { create_test_activity_group(name: "Sports") }
  let!(:painting) { Activity.create!(nombre: "Painting", activity_group: cultural_group) }
  let!(:music) { Activity.create!(nombre: "Music", activity_group: cultural_group) }
  let!(:football) { Activity.create!(nombre: "Football", activity_group: sports_group) }

  describe "people list" do
    it "shows people identifiers, pavilion, process links, and group activity status" do
      person = Person.create!(nombres: "Jane Example", dni: "1234567890", pabellon: "A-1")
      PersonActivity.create!(person: person, coursable: painting, mes: 3, anio: 2024, cargo: :instructor)

      visit people_dashboard_path(view: "detailed")

      expect(page).to have_content("Jane Example")
      expect(page).to have_content("1234567890")
      expect(page).to have_content("A-1")
      expect(page).to have_content("ID #{person.id}")
      expect(page).to have_link("Procesos por nombre", href: origin_people_path(s: "Jane Example"))
      expect(page).to have_link("Procesos por DNI", href: origin_people_path(s: "1234567890"))
      expect(page).to have_content("Cultural")
      expect(page).to have_content("Painting")
      expect(page).to have_content("March 2024")
      expect(page).to have_content("instructor")
      expect(page).to have_content("Music")
      ##
      # for now only showing Cultural, Deportivo & Laboral
      # expect(page).to have_content("Football")
      expect(page).to_not have_content("Football")
      expect(page).to have_content("Sin actividades")
    end

    it "shows only summary information in compact mode and activities in detailed mode" do
      person = Person.create!(nombres: "Taylor Example", dni: "1234567890", pabellon: "A-1")
      PersonActivity.create!(person: person, coursable: painting, mes: 3, anio: 2024, cargo: :instructor)

      visit people_dashboard_path

      expect(page).to have_content("Taylor Example")
      expect(page).to have_link("Lista detallada", href: people_dashboard_path(view: "detailed"))
      expect(page).not_to have_content("Painting")

      click_link "Lista detallada"

      expect(page).to have_content("Painting")
      expect(page).to have_content("March 2024")
      expect(page).to have_link("Procesos por nombre", href: origin_people_path(s: "Taylor Example"))
      expect(page).to have_link("Lista compacta", href: people_dashboard_path)
    end

    describe "for now only showing Cultural, Deportivo & Laboral" do
      let!(:cultural_group) { ActivityGroup.create!(nombre: "Eje Cultural") }
      let!(:deportivo_group) { ActivityGroup.create!(nombre: "Eje Deportivo") }
      let!(:laboral_group) { ActivityGroup.create!(nombre: "Eje Laboral") }
      let!(:sports_group) { ActivityGroup.create!(nombre: "Sports") }
      let!(:person) { Person.create!(nombres: "Jane Example", dni: "1234567890", pabellon: "A-1") }

      it {
        visit people_dashboard_path
        expect(page).to have_content("Cultural")
        expect(page).to have_content("Deportivo")
        expect(page).to have_content("Laboral")
        expect(page).to_not have_content("Educativo")
      }
    end

    it "filters people by a query longer than two characters" do
      Person.create!(nombres: "Jane Example", dni: "1234567890", pabellon: "A-1")
      Person.create!(nombres: "Alex Rivera", dni: "9999999999", pabellon: "B-2")

      visit people_dashboard_path(s: "Jane")

      expect(page).to have_content("Jane Example")
      expect(page).not_to have_content("Alex Rivera")
    end

    it "searches DNI values as well as names" do
      Person.create!(nombres: "Jane Example", dni: "1234567890", pabellon: "A-1")
      Person.create!(nombres: "Alex Rivera", dni: "9999999999", pabellon: "B-2")

      visit people_dashboard_path(s: "999")

      expect(page).to have_content("Alex Rivera")
      expect(page).not_to have_content("Jane Example")
    end

    it "ignores one- and two-character search strings" do
      Person.create!(nombres: "Jane Example", dni: "1234567890", pabellon: "A-1")
      Person.create!(nombres: "Alex Rivera", dni: "9999999999", pabellon: "B-2")

      visit people_dashboard_path(s: "Ja")

      expect(page).to have_content("Jane Example")
      expect(page).to have_content("Alex Rivera")
    end

    it "lists only present people on the present-only dashboard route" do
      present_person = Person.create!(nombres: "Jane Example", dni: "1234567890", estado: :presente, pabellon: "A-1")
      Person.create!(nombres: "Alex Rivera", dni: "9999999999", estado: :libre, pabellon: "B-2")

      visit people_presente_dashboard_path

      expect(page).to have_content("Jane Example")
      expect(page).to have_content(present_person.dni)
      expect(page).not_to have_content("Alex Rivera")
    end

    it "filters people by status" do
      Person.create!(nombres: "Jane Example", dni: "1234567890", estado: :presente, pabellon: "A-1")
      Person.create!(nombres: "Alex Rivera", dni: "9999999999", estado: :libre, pabellon: "B-2")

      visit people_dashboard_path(estado: Person.estados.fetch("libre"))

      expect(page).to have_content("Alex Rivera")
      expect(page).not_to have_content("Jane Example")
    end

    it "fills the search input with the selected person's name" do
      person = Person.create!(nombres: "Jane Example", dni: "1234567890", pabellon: "A-1")

      visit people_dashboard_path(person_id: person.id)

      expect(page).to have_field("s", with: "Jane Example")
    end

    it "filters by person_id and shows an empty state for a missing person" do
      person = Person.create!(nombres: "Jane Example", dni: "1234567890", pabellon: "A-1")
      Person.create!(nombres: "Alex Rivera", dni: "9999999999", pabellon: "B-2")

      visit people_dashboard_path(person_id: person.id)

      expect(page).to have_content("Jane Example")
      expect(page).not_to have_content("Alex Rivera")

      visit people_dashboard_path(person_id: -1)

      expect(page).not_to have_content("Jane Example")
      expect(page).not_to have_content("Alex Rivera")
    end
  end
end
