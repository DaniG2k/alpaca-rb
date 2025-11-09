# frozen_string_literal: true

require_relative "alpaca/version"
require_relative "alpaca/error"
require_relative "alpaca/configuration"
require_relative "alpaca/client"

# Resources
require_relative "alpaca/resources/base"
require_relative "alpaca/resources/account"
require_relative "alpaca/resources/orders"
require_relative "alpaca/resources/positions"
require_relative "alpaca/resources/assets"
require_relative "alpaca/resources/market_data"

# Main Alpaca module
module Alpaca
  class << self
    # Global configuration
    # @return [Alpaca::Configuration]
    def configuration
      @configuration ||= Configuration.new
    end

    # Configure the Alpaca client
    # @yield [configuration] Alpaca::Configuration
    # @example
    #   Alpaca.configure do |config|
    #     config.api_key = "your_api_key"
    #     config.api_secret = "your_api_secret"
    #     config.paper = true
    #   end
    def configure
      yield(configuration)
    end

    # Creates a new client instance
    # @param api_key [String] Alpaca API key
    # @param api_secret [String] Alpaca API secret
    # @param paper [Boolean] Use paper trading (default: true)
    # @return [Alpaca::Client]
    def new(api_key: nil, api_secret: nil, paper: true)
      Client.new(api_key: api_key, api_secret: api_secret, paper: paper)
    end
  end
end
