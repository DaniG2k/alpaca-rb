# frozen_string_literal: true

require "faraday"
require "faraday/retry"
require "json"

module Alpaca
  # Main client class for interacting with Alpaca API
  class Client
    attr_reader :config

    def initialize(api_key: nil, api_secret: nil, paper: true, endpoint: nil)
      @config = Configuration.new
      @config.api_key = api_key || ENV.fetch("ALPACA_API_KEY", nil)
      @config.api_secret = api_secret || ENV.fetch("ALPACA_API_SECRET", nil)
      @config.paper = paper
      @config.endpoint = endpoint

      @config.validate!
    end

    # Account resource
    # @return [Alpaca::Resources::Account]
    def account
      @account ||= Resources::Account.new(self)
    end

    # Orders resource
    # @return [Alpaca::Resources::Orders]
    def orders
      @orders ||= Resources::Orders.new(self)
    end

    # Positions resource
    # @return [Alpaca::Resources::Positions]
    def positions
      @positions ||= Resources::Positions.new(self)
    end

    # Assets resource
    # @return [Alpaca::Resources::Assets]
    def assets
      @assets ||= Resources::Assets.new(self)
    end

    # Market Data resource
    # @return [Alpaca::Resources::MarketData]
    def market_data
      @market_data ||= Resources::MarketData.new(self)
    end

    # Performs a GET request
    # @param path [String] API endpoint path
    # @param params [Hash] Query parameters
    # @return [Hash] Parsed JSON response
    def get(path, params: {})
      request(:get, path, params: params)
    end

    # Performs a POST request
    # @param path [String] API endpoint path
    # @param body [Hash] Request body
    # @return [Hash] Parsed JSON response
    def post(path, body: {})
      request(:post, path, body: body)
    end

    # Performs a PATCH request
    # @param path [String] API endpoint path
    # @param body [Hash] Request body
    # @return [Hash] Parsed JSON response
    def patch(path, body: {})
      request(:patch, path, body: body)
    end

    # Performs a DELETE request
    # @param path [String] API endpoint path
    # @return [Hash] Parsed JSON response
    def delete(path)
      request(:delete, path)
    end

    private

    # Creates a Faraday connection
    # @return [Faraday::Connection]
    def connection
      @connection ||= Faraday.new(url: @config.trading_endpoint) do |conn|
        conn.request :json
        conn.request :retry, max: 3, interval: 0.5, backoff_factor: 2
        conn.response :json, content_type: /\bjson$/
        conn.headers["APCA-API-KEY-ID"] = @config.api_key
        conn.headers["APCA-API-SECRET-KEY"] = @config.api_secret
        conn.adapter Faraday.default_adapter
      end
    end

    # Creates a Faraday connection for data endpoints
    # @return [Faraday::Connection]
    def data_connection
      @data_connection ||= Faraday.new(url: @config.data_endpoint) do |conn|
        conn.request :json
        conn.request :retry, max: 3, interval: 0.5, backoff_factor: 2
        conn.response :json, content_type: /\bjson$/
        conn.headers["APCA-API-KEY-ID"] = @config.api_key
        conn.headers["APCA-API-SECRET-KEY"] = @config.api_secret
        conn.adapter Faraday.default_adapter
      end
    end

    # Performs an HTTP request
    # @param method [Symbol] HTTP method (:get, :post, :patch, :delete)
    # @param path [String] API endpoint path
    # @param params [Hash] Query parameters (for GET requests)
    # @param body [Hash] Request body (for POST/PATCH requests)
    # @return [Hash] Parsed JSON response
    # @raise [Alpaca::Error] if request fails
    def request(method, path, params: {}, body: {})
      conn = path.start_with?("/v2/stocks", "/v2/crypto") ? data_connection : connection

      response = case method
                 when :get
                   conn.get(path, params)
                 when :post
                   conn.post(path, body)
                 when :patch
                   conn.patch(path, body)
                 when :delete
                   conn.delete(path)
                 end

      handle_response(response)
    rescue Faraday::TimeoutError => e
      raise TimeoutError, "Request timed out: #{e.message}"
    rescue Faraday::Error => e
      raise Error, "Request failed: #{e.message}"
    end

    # Handles HTTP response and raises appropriate errors
    # @param response [Faraday::Response]
    # @return [Hash] Parsed response body
    # @raise [Alpaca::Error] based on HTTP status code
    def handle_response(response)
      case response.status
      when 200..299
        response.body
      when 400
        raise BadRequestError.new(error_message(response), response)
      when 401
        raise UnauthorizedError.new(error_message(response), response)
      when 403
        raise ForbiddenError.new(error_message(response), response)
      when 404
        raise NotFoundError.new(error_message(response), response)
      when 422
        raise UnprocessableEntityError.new(error_message(response), response)
      when 429
        raise RateLimitError.new(error_message(response), response)
      when 500
        raise InternalServerError.new(error_message(response), response)
      when 503
        raise ServiceUnavailableError.new(error_message(response), response)
      else
        raise Error.new("Unexpected response status: #{response.status}", response)
      end
    end

    # Extracts error message from response
    # @param response [Faraday::Response]
    # @return [String] Error message
    def error_message(response)
      return "HTTP #{response.status}" unless response.body.is_a?(Hash)

      response.body["message"] || response.body["error"] || "HTTP #{response.status}"
    end
  end
end
