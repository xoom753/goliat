RSpec.configure do |config|
  config.include Devise::Test::IntegrationHelpers, type: :request
  config.include Warden::Test::Helpers, type: :feature

  config.before(:each, type: :request) do
    user = User.create!(username: "request-spec-#{SecureRandom.hex(8)}", password: "test-password")
    sign_in(user)
  end

  config.before(:each, type: :feature) do
    Warden.test_mode!
    user = User.create!(username: "feature-spec-#{SecureRandom.hex(8)}", password: "test-password")
    login_as(user, scope: :user)
  end

  config.after(:each, type: :feature) do
    Warden.test_reset!
  end
end
