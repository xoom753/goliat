module TestDataHelpers
  def create_test_user(username: "operator-#{SecureRandom.hex(4)}")
    User.create!(username: username, password: "test-password")
  end

  def create_test_person(**attributes)
    Person.create!({
      nombres: "Jane Example",
      dni: "1234567890",
      estado: :presente,
      pabellon: "A-1"
    }.merge(attributes))
  end

  def create_test_activity_group(name: "Eje Cultural")
    ActivityGroup.create!(nombre: name)
  end

  def create_test_activity(name: "Tejido", group_name: "Eje Cultural", activity_group: nil)
    activity_group ||= create_test_activity_group(name: group_name)
    Activity.create!(nombre: name, activity_group: activity_group)
  end

  def create_test_person_activity(person:, activity:, month: 3, year: 2024, cargo: :estudiante)
    PersonActivity.create!(
      person: person,
      coursable: activity,
      mes: month,
      anio: year,
      cargo: cargo
    )
  end

  def create_test_summary(**attributes)
    PersonEjesResumen.create!({
      nombres: "Casey Example",
      dni: "1234567890",
      tipo_porcentual: true
    }.merge(attributes))
  end
end
