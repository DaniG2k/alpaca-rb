# frozen_string_literal: true

require_relative "base"

module Alpaca
  module Resources
    # Positions resource for managing open positions
    class Positions < Base
      # List all open positions
      # @return [Array<Hash>] List of open positions
      # @example
      #   client.positions.list
      #   # => [
      #   #   {
      #   #     "asset_id" => "...",
      #   #     "symbol" => "AAPL",
      #   #     "qty" => "10",
      #   #     "avg_entry_price" => "150.00",
      #   #     "side" => "long",
      #   #     "market_value" => "1550.00",
      #   #     "cost_basis" => "1500.00",
      #   #     "unrealized_pl" => "50.00",
      #   #     "unrealized_plpc" => "0.0333",
      #   #     "current_price" => "155.00",
      #   #     ...
      #   #   }
      #   # ]
      def list
        get("/v2/positions")
      end

      # Get an open position by symbol
      # @param symbol [String] Symbol to get position for
      # @return [Hash] Position details
      # @example
      #   client.positions.get("AAPL")
      def get(symbol)
        super("/v2/positions/#{symbol}")
      end

      # Close all positions
      # @param cancel_orders [Boolean] Cancel all open orders as well
      # @return [Array<Hash>] List of positions being closed
      # @example
      #   client.positions.close_all(cancel_orders: true)
      def close_all(cancel_orders: false)
        params = { cancel_orders: cancel_orders }
        delete_with_params("/v2/positions", params: params)
      end

      # Close a position by symbol
      # @param symbol [String] Symbol to close position for
      # @param qty [Integer, Float] Quantity to close (optional, defaults to all)
      # @param percentage [Float] Percentage of position to close (0-100)
      # @return [Hash] Order created to close the position
      # @example
      #   # Close entire position
      #   client.positions.close("AAPL")
      #
      #   # Close 50% of position
      #   client.positions.close("AAPL", percentage: 50)
      #
      #   # Close specific quantity
      #   client.positions.close("AAPL", qty: 5)
      def close(symbol, qty: nil, percentage: nil)
        params = {}
        params[:qty] = qty if qty
        params[:percentage] = percentage if percentage

        delete_with_params("/v2/positions/#{symbol}", params: params)
      end

      # Exercise an options position
      # @param symbol [String] Symbol of the options contract
      # @return [Hash] Result of exercise request
      # @example
      #   client.positions.exercise("AAPL220121C00150000")
      def exercise(symbol)
        post("/v2/positions/#{symbol}/exercise", body: {})
      end

      private

      # DELETE request with query parameters
      # Faraday doesn't support body on DELETE, so we use params
      def delete_with_params(path, params: {})
        response = client.send(:connection).delete(path) do |req|
          req.params = params
        end
        client.send(:handle_response, response)
      end
    end
  end
end
