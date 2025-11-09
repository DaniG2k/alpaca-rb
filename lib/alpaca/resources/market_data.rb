# frozen_string_literal: true

require_relative "base"

module Alpaca
  module Resources
    # Market Data resource for retrieving market data (bars, quotes, trades)
    class MarketData < Base
      # Get historical bars (OHLCV) for stocks
      # @param symbols [String, Array<String>] Symbol or array of symbols
      # @param timeframe [String] Timeframe (1Min, 5Min, 15Min, 1Hour, 1Day, etc.)
      # @param start_time [String, Time] Start time (RFC3339 format or Time object)
      # @param end_time [String, Time] End time (RFC3339 format or Time object)
      # @param limit [Integer] Number of bars to return (max 10000)
      # @param adjustment [String] Price adjustment ("raw", "split", "dividend", "all")
      # @param feed [String] Data feed ("iex", "sip")
      # @param page_token [String] Pagination token
      # @return [Hash] Bars data with symbol as key
      # @example
      #   client.market_data.bars("AAPL", timeframe: "1Day", start_time: "2024-01-01", limit: 100)
      #   # => {
      #   #   "bars" => {
      #   #     "AAPL" => [
      #   #       {
      #   #         "t" => "2024-01-01T00:00:00Z",
      #   #         "o" => 150.00,
      #   #         "h" => 155.00,
      #   #         "l" => 149.00,
      #   #         "c" => 154.00,
      #   #         "v" => 1000000,
      #   #         "vw" => 152.50
      #   #       },
      #   #       ...
      #   #     ]
      #   #   },
      #   #   "next_page_token" => "..."
      #   # }
      def bars(symbols, timeframe:, start_time: nil, end_time: nil, limit: 1000, adjustment: "split", feed: "iex", page_token: nil)
        symbols_param = symbols.is_a?(Array) ? symbols.join(",") : symbols

        params = {
          symbols: symbols_param,
          timeframe: timeframe,
          limit: [limit, 10000].min,
          adjustment: adjustment,
          feed: feed
        }
        params[:start] = format_time(start_time) if start_time
        params[:end] = format_time(end_time) if end_time
        params[:page_token] = page_token if page_token

        get("/v2/stocks/bars", params: params)
      end

      # Get latest bars for stocks
      # @param symbols [String, Array<String>] Symbol or array of symbols
      # @param feed [String] Data feed ("iex", "sip")
      # @return [Hash] Latest bars with symbol as key
      # @example
      #   client.market_data.latest_bars(["AAPL", "GOOGL"])
      def latest_bars(symbols, feed: "iex")
        symbols_param = symbols.is_a?(Array) ? symbols.join(",") : symbols
        params = { symbols: symbols_param, feed: feed }

        get("/v2/stocks/bars/latest", params: params)
      end

      # Get latest quotes for stocks
      # @param symbols [String, Array<String>] Symbol or array of symbols
      # @param feed [String] Data feed ("iex", "sip")
      # @return [Hash] Latest quotes with symbol as key
      # @example
      #   client.market_data.latest_quotes("AAPL")
      #   # => {
      #   #   "quotes" => {
      #   #     "AAPL" => {
      #   #       "t" => "2024-01-15T16:00:00Z",
      #   #       "ax" => "P",
      #   #       "ap" => 155.50,
      #   #       "as" => 100,
      #   #       "bx" => "P",
      #   #       "bp" => 155.45,
      #   #       "bs" => 200
      #   #     }
      #   #   }
      #   # }
      def latest_quotes(symbols, feed: "iex")
        symbols_param = symbols.is_a?(Array) ? symbols.join(",") : symbols
        params = { symbols: symbols_param, feed: feed }

        get("/v2/stocks/quotes/latest", params: params)
      end

      # Get latest trades for stocks
      # @param symbols [String, Array<String>] Symbol or array of symbols
      # @param feed [String] Data feed ("iex", "sip")
      # @return [Hash] Latest trades with symbol as key
      # @example
      #   client.market_data.latest_trades("AAPL")
      def latest_trades(symbols, feed: "iex")
        symbols_param = symbols.is_a?(Array) ? symbols.join(",") : symbols
        params = { symbols: symbols_param, feed: feed }

        get("/v2/stocks/trades/latest", params: params)
      end

      # Get historical quotes for stocks
      # @param symbols [String, Array<String>] Symbol or array of symbols
      # @param start_time [String, Time] Start time
      # @param end_time [String, Time] End time
      # @param limit [Integer] Number of quotes to return (max 10000)
      # @param feed [String] Data feed ("iex", "sip")
      # @param page_token [String] Pagination token
      # @return [Hash] Quotes data
      def quotes(symbols, start_time: nil, end_time: nil, limit: 1000, feed: "iex", page_token: nil)
        symbols_param = symbols.is_a?(Array) ? symbols.join(",") : symbols

        params = {
          symbols: symbols_param,
          limit: [limit, 10000].min,
          feed: feed
        }
        params[:start] = format_time(start_time) if start_time
        params[:end] = format_time(end_time) if end_time
        params[:page_token] = page_token if page_token

        get("/v2/stocks/quotes", params: params)
      end

      # Get historical trades for stocks
      # @param symbols [String, Array<String>] Symbol or array of symbols
      # @param start_time [String, Time] Start time
      # @param end_time [String, Time] End time
      # @param limit [Integer] Number of trades to return (max 10000)
      # @param feed [String] Data feed ("iex", "sip")
      # @param page_token [String] Pagination token
      # @return [Hash] Trades data
      def trades(symbols, start_time: nil, end_time: nil, limit: 1000, feed: "iex", page_token: nil)
        symbols_param = symbols.is_a?(Array) ? symbols.join(",") : symbols

        params = {
          symbols: symbols_param,
          limit: [limit, 10000].min,
          feed: feed
        }
        params[:start] = format_time(start_time) if start_time
        params[:end] = format_time(end_time) if end_time
        params[:page_token] = page_token if page_token

        get("/v2/stocks/trades", params: params)
      end

      # Get snapshots for stocks (latest quote, trade, bar, prev daily bar)
      # @param symbols [String, Array<String>] Symbol or array of symbols
      # @param feed [String] Data feed ("iex", "sip")
      # @return [Hash] Snapshots with symbol as key
      # @example
      #   client.market_data.snapshots("AAPL")
      def snapshots(symbols, feed: "iex")
        symbols_param = symbols.is_a?(Array) ? symbols.join(",") : symbols
        params = { symbols: symbols_param, feed: feed }

        get("/v2/stocks/snapshots", params: params)
      end

      # Cryptocurrency Market Data

      # Get historical bars for crypto
      # @param symbols [String, Array<String>] Symbol or array of symbols (e.g., "BTC/USD")
      # @param timeframe [String] Timeframe (1Min, 5Min, 15Min, 1Hour, 1Day)
      # @param start_time [String, Time] Start time
      # @param end_time [String, Time] End time
      # @param limit [Integer] Number of bars to return (max 10000)
      # @param page_token [String] Pagination token
      # @return [Hash] Crypto bars data
      # @example
      #   client.market_data.crypto_bars("BTC/USD", timeframe: "1Hour", limit: 100)
      def crypto_bars(symbols, timeframe:, start_time: nil, end_time: nil, limit: 1000, page_token: nil)
        symbols_param = symbols.is_a?(Array) ? symbols.join(",") : symbols

        params = {
          symbols: symbols_param,
          timeframe: timeframe,
          limit: [limit, 10000].min
        }
        params[:start] = format_time(start_time) if start_time
        params[:end] = format_time(end_time) if end_time
        params[:page_token] = page_token if page_token

        get("/v2/crypto/bars", params: params)
      end

      # Get latest crypto trades
      # @param symbols [String, Array<String>] Crypto symbols
      # @return [Hash] Latest crypto trades
      # @example
      #   client.market_data.latest_crypto_trades("BTC/USD")
      def latest_crypto_trades(symbols)
        symbols_param = symbols.is_a?(Array) ? symbols.join(",") : symbols
        params = { symbols: symbols_param }

        get("/v2/crypto/latest/trades", params: params)
      end

      # Get latest crypto quotes
      # @param symbols [String, Array<String>] Crypto symbols
      # @return [Hash] Latest crypto quotes
      # @example
      #   client.market_data.latest_crypto_quotes("BTC/USD")
      def latest_crypto_quotes(symbols)
        symbols_param = symbols.is_a?(Array) ? symbols.join(",") : symbols
        params = { symbols: symbols_param }

        get("/v2/crypto/latest/quotes", params: params)
      end

      # Get crypto snapshots
      # @param symbols [String, Array<String>] Crypto symbols
      # @return [Hash] Crypto snapshots
      # @example
      #   client.market_data.crypto_snapshots("BTC/USD")
      def crypto_snapshots(symbols)
        symbols_param = symbols.is_a?(Array) ? symbols.join(",") : symbols
        params = { symbols: symbols_param }

        get("/v2/crypto/snapshots", params: params)
      end

      private

      # Format time to RFC3339 format
      # @param time [String, Time] Time object or string
      # @return [String] RFC3339 formatted time string
      def format_time(time)
        return time if time.is_a?(String)

        time.respond_to?(:iso8601) ? time.iso8601 : time.to_s
      end
    end
  end
end
