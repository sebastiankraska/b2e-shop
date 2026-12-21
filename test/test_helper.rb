ENV["RAILS_ENV"] ||= "test"
# Nothing answers here, so tests never measure a shop that happens to run on this machine.
ENV["SHOP_URL"] = "http://127.0.0.1:9"
require_relative "../config/environment"
require "rails/test_help"
require_relative "test_helpers/session_test_helper"

module ActiveSupport
  class TestCase
    # Run tests in parallel with specified workers
    parallelize(workers: :number_of_processors)

    # Setup all fixtures in test/fixtures/*.yml for all tests in alphabetical order.
    fixtures :all

    # Add more helper methods to be used by all tests here...
  end
end
