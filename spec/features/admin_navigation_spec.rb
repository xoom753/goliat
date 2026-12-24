require "rails_helper"

RSpec.describe "Admin navigation", type: :feature do
  it "hides admin links from regular users", regular_user: true do
    visit root_path

    expect(page).not_to have_link("Usuarios")
    expect(page).not_to have_link("Registros")
    expect(page).not_to have_link("Visitas")
    expect(page).not_to have_link("Jobs")
    expect(page).not_to have_link("DB")
  end

  it "shows admin links to admins", :admin do
    visit root_path

    expect(page).to have_link("Usuarios")
    expect(page).to have_link("Registros")
    expect(page).to have_link("Visitas")
    expect(page).to have_link("Jobs")
    expect(page).to have_link("DB")
  end
end
