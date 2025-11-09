# frozen_string_literal: true

require_relative "base"

module Alpaca
  module Resources
    # Orders resource for managing orders
    class Orders < Base
      # List all orders
      # @param status [String] Filter by status (open, closed, all)
      # @param limit [Integer] Number of orders to return (max 500)
      # @param after [String] Filter orders after this time (RFC3339 format)
      # @param until_time [String] Filter orders until this time (RFC3339 format)
      # @param direction [String] Sort direction (asc, desc)
      # @param nested [Boolean] Include nested orders
      # @param symbols [Array<String>] Filter by symbols
      # @return [Array<Hash>] List of orders
      # @example
      #   client.orders.list(status: "open", limit: 50)
      def list(status: "open", limit: 50, after: nil, until_time: nil, direction: "desc", nested: false, symbols: nil)
        params = {
          status: status,
          limit: [limit, 500].min,
          direction: direction,
          nested: nested
        }
        params[:after] = after if after
        params[:until] = until_time if until_time
        params[:symbols] = symbols.join(",") if symbols

        get("/v2/orders", params: params)
      end

      # Create a new order
      # @param symbol [String] Symbol to trade
      # @param qty [Integer, Float] Number of shares (can be fractional)
      # @param side [String] Order side ("buy" or "sell")
      # @param type [String] Order type ("market", "limit", "stop", "stop_limit", "trailing_stop")
      # @param time_in_force [String] Time in force ("day", "gtc", "ioc", "fok")
      # @param limit_price [Float] Limit price (required for limit and stop_limit orders)
      # @param stop_price [Float] Stop price (required for stop and stop_limit orders)
      # @param trail_price [Float] Trail price (for trailing_stop orders)
      # @param trail_percent [Float] Trail percent (for trailing_stop orders)
      # @param extended_hours [Boolean] Allow order execution during extended hours
      # @param client_order_id [String] Client-specified order ID
      # @param order_class [String] Order class ("simple", "bracket", "oco", "oto")
      # @param take_profit [Hash] Take profit params {:limit_price => Float}
      # @param stop_loss [Hash] Stop loss params {:stop_price => Float, :limit_price => Float}
      # @return [Hash] Created order details
      # @example
      #   # Market order
      #   client.orders.create(
      #     symbol: "AAPL",
      #     qty: 10,
      #     side: "buy",
      #     type: "market",
      #     time_in_force: "day"
      #   )
      #
      #   # Limit order with bracket (take profit + stop loss)
      #   client.orders.create(
      #     symbol: "AAPL",
      #     qty: 10,
      #     side: "buy",
      #     type: "limit",
      #     limit_price: 150.00,
      #     time_in_force: "gtc",
      #     order_class: "bracket",
      #     take_profit: { limit_price: 160.00 },
      #     stop_loss: { stop_price: 145.00 }
      #   )
      def create(symbol:, qty:, side:, type:, time_in_force:, limit_price: nil, stop_price: nil,
                 trail_price: nil, trail_percent: nil, extended_hours: false, client_order_id: nil,
                 order_class: nil, take_profit: nil, stop_loss: nil)
        body = {
          symbol: symbol,
          qty: qty,
          side: side,
          type: type,
          time_in_force: time_in_force,
          extended_hours: extended_hours
        }

        body[:limit_price] = limit_price if limit_price
        body[:stop_price] = stop_price if stop_price
        body[:trail_price] = trail_price if trail_price
        body[:trail_percent] = trail_percent if trail_percent
        body[:client_order_id] = client_order_id if client_order_id
        body[:order_class] = order_class if order_class
        body[:take_profit] = take_profit if take_profit
        body[:stop_loss] = stop_loss if stop_loss

        post("/v2/orders", body: body)
      end

      # Get an order by ID
      # @param order_id [String] Order ID or client_order_id
      # @param nested [Boolean] Include nested orders
      # @return [Hash] Order details
      # @example
      #   client.orders.get("order-id-123")
      def get(order_id, nested: false)
        params = { nested: nested }
        super("/v2/orders/#{order_id}", params: params)
      end

      # Get an order by client order ID
      # @param client_order_id [String] Client order ID
      # @return [Hash] Order details
      # @example
      #   client.orders.get_by_client_order_id("my-order-123")
      def get_by_client_order_id(client_order_id)
        get("/v2/orders:by_client_order_id", params: { client_order_id: client_order_id })
      end

      # Replace an existing order
      # @param order_id [String] Order ID to replace
      # @param qty [Integer, Float] New quantity
      # @param limit_price [Float] New limit price
      # @param stop_price [Float] New stop price
      # @param trail [Float] New trail price or percent
      # @param time_in_force [String] New time in force
      # @param client_order_id [String] New client order ID
      # @return [Hash] Updated order details
      # @example
      #   client.orders.replace("order-id-123", qty: 20, limit_price: 155.00)
      def replace(order_id, qty: nil, limit_price: nil, stop_price: nil, trail: nil, time_in_force: nil, client_order_id: nil)
        body = {}
        body[:qty] = qty if qty
        body[:limit_price] = limit_price if limit_price
        body[:stop_price] = stop_price if stop_price
        body[:trail] = trail if trail
        body[:time_in_force] = time_in_force if time_in_force
        body[:client_order_id] = client_order_id if client_order_id

        patch("/v2/orders/#{order_id}", body: body)
      end

      # Cancel an order
      # @param order_id [String] Order ID to cancel
      # @return [Hash] Cancelled order details
      # @example
      #   client.orders.cancel("order-id-123")
      def cancel(order_id)
        delete("/v2/orders/#{order_id}")
      end

      # Cancel all orders
      # @return [Array<Hash>] List of cancelled orders
      # @example
      #   client.orders.cancel_all
      def cancel_all
        delete("/v2/orders")
      end
    end
  end
end
