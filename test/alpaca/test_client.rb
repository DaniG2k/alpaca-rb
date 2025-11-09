# frozen_string_literal: true

require "test_helper"

module Alpaca
  class TestClient < Minitest::Test
    def test_client_initialization_with_api_credentials
      client = Alpaca::Client.new(
        api_key: "test_key",
        api_secret: "test_secret",
        paper: true
      )

      assert_instance_of Alpaca::Client, client
      assert_equal "test_key", client.config.api_key
      assert_equal "test_secret", client.config.api_secret
      assert client.config.paper
    end

    def test_client_initialization_missing_credentials
      assert_raises(Alpaca::ConfigurationError) do
        Alpaca::Client.new(api_key: nil, api_secret: nil, paper: true)
      end
    end

    def test_client_has_resource_methods
      client = Alpaca::Client.new(
        api_key: "test_key",
        api_secret: "test_secret",
        paper: true
      )

      assert_respond_to client, :account
      assert_respond_to client, :orders
      assert_respond_to client, :positions
      assert_respond_to client, :assets
      assert_respond_to client, :market_data
    end

    def test_client_resources_are_memoized
      client = Alpaca::Client.new(
        api_key: "test_key",
        api_secret: "test_secret",
        paper: true
      )

      assert_same client.account, client.account
      assert_same client.orders, client.orders
    end
  end
end
