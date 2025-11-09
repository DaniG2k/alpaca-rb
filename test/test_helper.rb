# frozen_string_literal: true

$LOAD_PATH.unshift File.expand_path("../lib", __dir__)
require "alpaca"
require "webmock/minitest"
require "vcr"

require "minitest/autorun"
require "minitest/reporters"

Minitest::Reporters.use! Minitest::Reporters::SpecReporter.new

VCR.configure do |config|
  config.cassette_library_dir = "test/fixtures/vcr_cassettes"
  config.hook_into :webmock
  config.filter_sensitive_data("<ALPACA_API_KEY>") { ENV["ALPACA_API_KEY"] }
  config.filter_sensitive_data("<ALPACA_API_SECRET>") { ENV["ALPACA_API_SECRET"] }
end
