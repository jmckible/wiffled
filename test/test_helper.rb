ENV["RAILS_ENV"] ||= "test"
require_relative "../config/environment"
require "rails/test_help"
require "archive/scrubber"

# The seeds are the site's content, so the tests run against them rather than fixtures.
Rails.application.load_seed

class ActiveSupport::TestCase
  self.use_transactional_tests = true
end
