# frozen_string_literal: true

require_relative "base"

module Alpaca
  module Resources
    # Account resource for managing trading account
    class Account < Base
      # Get account information
      # @return [Hash] Account details including buying power, cash, portfolio value, etc.
      # @example
      #   client.account.get
      #   # => {
      #   #   "id" => "...",
      #   #   "account_number" => "...",
      #   #   "status" => "ACTIVE",
      #   #   "currency" => "USD",
      #   #   "buying_power" => "100000.00",
      #   #   "cash" => "100000.00",
      #   #   "portfolio_value" => "100000.00",
      #   #   "pattern_day_trader" => false,
      #   #   ...
      #   # }
      def get
        super("/v2/account")
      end

      # Get account portfolio history
      # @param period [String] The duration of the data (1D, 1W, 1M, 3M, 1Y, all)
      # @param timeframe [String] The timeframe of bars (1Min, 5Min, 15Min, 1H, 1D)
      # @param date_end [String] The date the data should end on (format: YYYY-MM-DD)
      # @param extended_hours [Boolean] Include extended hours
      # @return [Hash] Portfolio history with timestamps, equity, profit/loss, etc.
      # @example
      #   client.account.portfolio_history(period: "1M", timeframe: "1D")
      def portfolio_history(period: "1M", timeframe: "1D", date_end: nil, extended_hours: false)
        params = {
          period: period,
          timeframe: timeframe,
          extended_hours: extended_hours
        }
        params[:date_end] = date_end if date_end

        get("/v2/account/portfolio/history", params: params)
      end

      # Get account configurations
      # @return [Hash] Account configuration including DTBP check, trade confirm email, etc.
      def configurations
        get("/v2/account/configurations")
      end

      # Update account configurations
      # @param dtbp_check [String] Day trade buying power check ("entry" or "exit")
      # @param no_shorting [Boolean] Disable short selling
      # @param suspend_trade [Boolean] Suspend trading
      # @param trade_confirm_email [String] Trade confirmation email setting ("all" or "none")
      # @return [Hash] Updated account configuration
      # @example
      #   client.account.update_configurations(
      #     dtbp_check: "entry",
      #     no_shorting: false,
      #     trade_confirm_email: "none"
      #   )
      def update_configurations(dtbp_check: nil, no_shorting: nil, suspend_trade: nil, trade_confirm_email: nil)
        body = {}
        body[:dtbp_check] = dtbp_check if dtbp_check
        body[:no_shorting] = no_shorting unless no_shorting.nil?
        body[:suspend_trade] = suspend_trade unless suspend_trade.nil?
        body[:trade_confirm_email] = trade_confirm_email if trade_confirm_email

        patch("/v2/account/configurations", body: body)
      end

      # Get account activities
      # @param activity_types [Array<String>] Activity types to include (FILL, TRANS, etc.)
      # @param date [String] Filter by date (YYYY-MM-DD)
      # @param until_date [String] Filter activities until this date
      # @param after [String] Filter activities after this date
      # @param direction [String] Sort direction ("asc" or "desc")
      # @param page_size [Integer] Number of results per page (max 100)
      # @param page_token [String] Pagination token
      # @return [Array<Hash>] List of account activities
      # @example
      #   client.account.activities(activity_types: ["FILL"], page_size: 50)
      def activities(activity_types: nil, date: nil, until_date: nil, after: nil, direction: "desc", page_size: 100, page_token: nil)
        params = {
          direction: direction,
          page_size: [page_size, 100].min
        }
        params[:activity_types] = activity_types.join(",") if activity_types
        params[:date] = date if date
        params[:until] = until_date if until_date
        params[:after] = after if after
        params[:page_token] = page_token if page_token

        get("/v2/account/activities", params: params)
      end
    end
  end
end
