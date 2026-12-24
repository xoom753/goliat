ENV["RAILS_ENV"] = "test"

require "simplecov"
SimpleCov.start "rails"

require File.expand_path("../../config/environment", __FILE__)
require "rspec/rails"
require Rails.root.join("spec/support/test_data")

Dir["#{Rails.root}/spec/support/**/*.rb"].sort.each { |file| require file }

ActiveRecord::Migration.maintain_test_schema!

RSpec.configure do |config|
  config.use_transactional_fixtures = true
  config.infer_spec_type_from_file_location!
  config.filter_rails_from_backtrace!
  config.order = :random
  config.include TestDataHelpers
end
