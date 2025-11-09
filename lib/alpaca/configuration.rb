# frozen_string_literal: true

module Alpaca
  # Configuration class for Alpaca client
  class Configuration
    attr_accessor :api_key, :api_secret, :endpoint, :data_endpoint, :paper

    # Default API endpoints
    LIVE_ENDPOINT = "https://api.alpaca.markets"
    PAPER_ENDPOINT = "https://paper-api.alpaca.markets"
    DATA_ENDPOINT = "https://data.alpaca.markets"

    def initialize
      @paper = true
      @endpoint = nil
      @data_endpoint = DATA_ENDPOINT
      @api_key = nil
      @api_secret = nil
    end

    # Returns the trading endpoint based on paper trading mode
    # @return [String] The API endpoint URL
    def trading_endpoint
      @endpoint || (paper ? PAPER_ENDPOINT : LIVE_ENDPOINT)
    end

    # Validates that required configuration is present
    # @raise [ConfigurationError] if api_key or api_secret is missing
    def validate!
      raise ConfigurationError, "api_key is required" if api_key.nil? || api_key.empty?
      raise ConfigurationError, "api_secret is required" if api_secret.nil? || api_secret.empty?
    end

    # Returns configuration as a hash
    # @return [Hash] Configuration settings
    def to_h
      {
        api_key: api_key,
        api_secret: api_secret&.slice(0, 4)&.+("****"), # Mask secret in output
        endpoint: trading_endpoint,
        data_endpoint: data_endpoint,
        paper: paper
      }
    end
  end
end
