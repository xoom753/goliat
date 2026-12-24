RSpec.configure do |config|
  config.include Devise::Test::IntegrationHelpers, type: :request
  config.include Warden::Test::Helpers, type: :feature
  config.include TestDataHelpers, type: :request
  config.include TestDataHelpers, type: :feature

  config.before(:each, type: :request) do |example|
    allow_any_instance_of(ActionDispatch::Request).to receive(:remote_ip).and_return("127.0.0.1")
    next if example.metadata[:unauthenticated]

    Warden.test_mode!
    is_admin = !example.metadata[:regular_user]
    user = User.create!(username: "request-spec-#{SecureRandom.hex(8)}", password: "test-password", admin: is_admin)
    sign_in(user, scope: :user)
  end

  config.before(:each, type: :feature) do |example|
    allow_any_instance_of(ActionDispatch::Request).to receive(:remote_ip).and_return("127.0.0.1")
    next if example.metadata[:unauthenticated]

    Warden.test_mode!
    is_admin = !example.metadata[:regular_user]
    user = User.create!(username: "feature-spec-#{SecureRandom.hex(8)}", password: "test-password", admin: is_admin)
    login_as(user, scope: :user)
  end

  config.after(:each, type: :request) do
    Warden.test_reset!
  end

  config.after(:each, type: :feature) do
    Warden.test_reset!
  end
end
