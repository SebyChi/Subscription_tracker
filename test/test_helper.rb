ENV["RAILS_ENV"] ||= "test"
require_relative "../config/environment"
require_relative "helpers/params_helper.rb"
require "rails/test_help"
require "minitest/autorun"
require "minitest/mock"
require "mocha/minitest"
require "webmock"

WebMock.disable_net_connect!(allow_localhost: true)

WebMock.stub_request(:get, %r{v6\.exchangerate-api\.com})
       .to_return(
         status: 200,
         body: {
           conversion_rates: {
             "USD" => 1.0,
             "EUR" => 0.85
           }
         }.to_json,
         headers: { "Content-Type" => "application/json" }
       )


module ActiveSupport
  class TestCase
    # Run tests in parallel with specified workers
    parallelize(workers: :number_of_processors)

    # Setup all fixtures in test/fixtures/*.yml for all tests in alphabetical order.
    fixtures :all

    # Add more helper methods to be used by all tests here...
    include FactoryBot::Syntax::Methods
    include UsersHelper
    include ParamsHelper
  end
end
