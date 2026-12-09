RSpec.configure do |config|
  config.include Devise::Test::IntegrationHelpers, type: :request
  config.include Warden::Test::Helpers, type: :feature

  config.before(:each, type: :request) do |example|
    next if example.metadata[:unauthenticated]

    allow_any_instance_of(ActionDispatch::Request).to receive(:remote_ip).and_return("127.0.0.1")
    Warden.test_mode!
    user = User.create!(username: "request-spec-#{SecureRandom.hex(8)}", password: "test-password")
    sign_in(user)
  end

  config.before(:each, type: :feature) do |example|
    next if example.metadata[:unauthenticated]

    allow_any_instance_of(ActionDispatch::Request).to receive(:remote_ip).and_return("127.0.0.1")
    Warden.test_mode!
    user = User.create!(username: "feature-spec-#{SecureRandom.hex(8)}", password: "test-password")
    login_as(user, scope: :user)
  end

  config.after(:each, type: :request) do
    Warden.test_reset!
  end

  config.after(:each, type: :feature) do
    Warden.test_reset!
  end
end
