# Alpaca-RB

A modern, comprehensive Ruby client for the [Alpaca Trading API](https://alpaca.markets). Trade stocks and crypto with commission-free trading, both paper and live.

## Features

- ✅ Complete API coverage (Account, Orders, Positions, Assets, Market Data)
- ✅ Support for both paper and live trading
- ✅ Market data for stocks and cryptocurrency
- ✅ Historical bars (OHLCV), quotes, and trades
- ✅ Automatic retry with exponential backoff
- ✅ Comprehensive error handling
- ✅ Full test coverage
- ✅ Simple, intuitive API

## Installation

Add this line to your application's Gemfile:

```ruby
gem 'alpaca-rb'
```

And then execute:

```bash
$ bundle install
```

Or install it yourself as:

```bash
$ gem install alpaca-rb
```

## Quick Start

```ruby
require 'alpaca'

# Create a client (paper trading by default)
client = Alpaca::Client.new(
  api_key: ENV['ALPACA_API_KEY'],
  api_secret: ENV['ALPACA_API_SECRET'],
  paper: true
)

# Get account information
account = client.account.get
puts "Buying Power: $#{account['buying_power']}"

# Get latest price for a stock
quote = client.market_data.latest_quotes("AAPL")
puts "AAPL: $#{quote['quotes']['AAPL']['ap']}"

# Place a market order
order = client.orders.create(
  symbol: "AAPL",
  qty: 10,
  side: "buy",
  type: "market",
  time_in_force: "day"
)
puts "Order placed: #{order['id']}"
```

## Full API Documentation

See the [examples](examples/) directory for comprehensive usage examples.

### Account Resource

```ruby
client.account.get                   # Get account info
client.account.portfolio_history     # Get portfolio history
client.account.configurations        # Get account configurations
client.account.update_configurations # Update configurations
client.account.activities            # Get account activities
```

### Orders Resource

```ruby
client.orders.list                   # List orders
client.orders.create                 # Create order (market, limit, stop, etc.)
client.orders.get(order_id)          # Get order by ID
client.orders.replace(order_id)      # Replace an order
client.orders.cancel(order_id)       # Cancel an order
client.orders.cancel_all             # Cancel all orders
```

### Positions Resource

```ruby
client.positions.list                # List all positions
client.positions.get(symbol)         # Get position by symbol
client.positions.close(symbol)       # Close a position
client.positions.close_all           # Close all positions
```

### Assets Resource

```ruby
client.assets.list                   # List all assets
client.assets.get(symbol)            # Get asset by symbol
client.assets.search(query)          # Search assets
```

### Market Data Resource

```ruby
# Stocks
client.market_data.bars(symbol, timeframe:, start_time:, limit:)
client.market_data.latest_bars(symbols)
client.market_data.latest_quotes(symbols)
client.market_data.latest_trades(symbols)
client.market_data.snapshots(symbols)

# Cryptocurrency
client.market_data.crypto_bars(symbol, timeframe:, limit:)
client.market_data.latest_crypto_trades(symbols)
client.market_data.latest_crypto_quotes(symbols)
client.market_data.crypto_snapshots(symbols)
```

## Paper Trading vs Live Trading

**Always start with paper trading!**

```ruby
# Paper trading (recommended for testing)
paper_client = Alpaca::Client.new(
  api_key: ENV['ALPACA_PAPER_API_KEY'],
  api_secret: ENV['ALPACA_PAPER_API_SECRET'],
  paper: true
)

# Live trading (use with caution!)
live_client = Alpaca::Client.new(
  api_key: ENV['ALPACA_LIVE_API_KEY'],
  api_secret: ENV['ALPACA_LIVE_API_SECRET'],
  paper: false
)
```

## Development

After checking out the repo, run `bin/setup` to install dependencies. Then, run `rake test` to run the tests. You can also run `bin/console` for an interactive prompt that will allow you to experiment.

To install this gem onto your local machine, run `bundle exec rake install`.

## Contributing

Bug reports and pull requests are welcome on GitHub at https://github.com/yourusername/alpaca-rb.

## License

The gem is available as open source under the terms of the [MIT License](https://opensource.org/licenses/MIT).

## Disclaimer

This software is for educational purposes only. Use at your own risk. The authors and contributors are not responsible for any financial losses incurred through the use of this software. Always test with paper trading before using live trading.

## Resources

- [Alpaca API Documentation](https://alpaca.markets/docs/)
- [Alpaca Paper Trading](https://app.alpaca.markets/paper/dashboard/overview)
