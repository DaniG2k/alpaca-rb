# frozen_string_literal: true

require_relative "base"

module Alpaca
  module Resources
    # Assets resource for querying tradable assets
    class Assets < Base
      # List all assets
      # @param status [String] Filter by status (active, inactive)
      # @param asset_class [String] Filter by asset class (us_equity, crypto)
      # @param exchange [String] Filter by exchange (NASDAQ, NYSE, AMEX, etc.)
      # @param attributes [Array<String>] Filter by attributes (ptp_no_exception, ptp_with_exception)
      # @return [Array<Hash>] List of assets
      # @example
      #   client.assets.list(status: "active", asset_class: "us_equity")
      #   # => [
      #   #   {
      #   #     "id" => "...",
      #   #     "class" => "us_equity",
      #   #     "exchange" => "NASDAQ",
      #   #     "symbol" => "AAPL",
      #   #     "name" => "Apple Inc.",
      #   #     "status" => "active",
      #   #     "tradable" => true,
      #   #     "marginable" => true,
      #   #     "shortable" => true,
      #   #     "easy_to_borrow" => true,
      #   #     "fractionable" => true
      #   #   },
      #   #   ...
      #   # ]
      def list(status: nil, asset_class: nil, exchange: nil, attributes: nil)
        params = {}
        params[:status] = status if status
        params[:asset_class] = asset_class if asset_class
        params[:exchange] = exchange if exchange
        params[:attributes] = attributes.join(",") if attributes

        get("/v2/assets", params: params)
      end

      # Get an asset by symbol or asset ID
      # @param symbol_or_id [String] Symbol or asset ID
      # @return [Hash] Asset details
      # @example
      #   client.assets.get("AAPL")
      #   # => {
      #   #   "id" => "...",
      #   #   "class" => "us_equity",
      #   #   "exchange" => "NASDAQ",
      #   #   "symbol" => "AAPL",
      #   #   "name" => "Apple Inc.",
      #   #   "status" => "active",
      #   #   "tradable" => true,
      #   #   "marginable" => true,
      #   #   "shortable" => true,
      #   #   "easy_to_borrow" => true,
      #   #   "fractionable" => true
      #   # }
      def get(symbol_or_id)
        super("/v2/assets/#{symbol_or_id}")
      end

      # Find assets by symbol or name (search)
      # @param query [String] Search query
      # @param limit [Integer] Maximum number of results (default: 50)
      # @return [Array<Hash>] List of matching assets
      # @example
      #   client.assets.search("Apple")
      def search(query, limit: 50)
        all_assets = list(status: "active")
        results = all_assets.select do |asset|
          asset["symbol"].downcase.include?(query.downcase) ||
            asset["name"].downcase.include?(query.downcase)
        end
        results.take(limit)
      end
    end
  end
end
