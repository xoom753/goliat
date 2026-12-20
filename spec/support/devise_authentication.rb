RSpec.configure do |config|
  config.include Devise::Test::IntegrationHelpers, type: :request
  config.include Warden::Test::Helpers, type: :feature
  config.include TestDataHelpers, type: :request
  config.include TestDataHelpers, type: :feature

  config.before(:each, type: :request) do |example|
    allow_any_instance_of(ActionDispatch::Request).to receive(:remote_ip).and_return("127.0.0.1")
    next if example.metadata[:unauthenticated]

    Warden.test_mode!
    sign_in(create_test_user(username: "request-spec-#{SecureRandom.hex(8)}"))
  end

  config.before(:each, type: :feature) do |example|
    allow_any_instance_of(ActionDispatch::Request).to receive(:remote_ip).and_return("127.0.0.1")
    next if example.metadata[:unauthenticated]

    Warden.test_mode!
    login_as(create_test_user(username: "feature-spec-#{SecureRandom.hex(8)}"), scope: :user)
  end

  config.after(:each, type: :request) do
    Warden.test_reset!
  end

  config.after(:each, type: :feature) do
    Warden.test_reset!
  end
end
