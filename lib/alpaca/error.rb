# frozen_string_literal: true

module Alpaca
  # Base error class for all Alpaca errors
  class Error < StandardError
    attr_reader :response

    def initialize(message = nil, response = nil)
      @response = response
      super(message)
    end
  end

  # Raised when API returns a 400 HTTP status code
  class BadRequestError < Error; end

  # Raised when API returns a 401 HTTP status code
  class UnauthorizedError < Error; end

  # Raised when API returns a 403 HTTP status code
  class ForbiddenError < Error; end

  # Raised when API returns a 404 HTTP status code
  class NotFoundError < Error; end

  # Raised when API returns a 422 HTTP status code
  class UnprocessableEntityError < Error; end

  # Raised when API returns a 429 HTTP status code (rate limited)
  class RateLimitError < Error; end

  # Raised when API returns a 500 HTTP status code
  class InternalServerError < Error; end

  # Raised when API returns a 503 HTTP status code
  class ServiceUnavailableError < Error; end

  # Raised when a timeout occurs
  class TimeoutError < Error; end

  # Raised when a required configuration is missing
  class ConfigurationError < Error; end
end
