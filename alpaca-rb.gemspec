# frozen_string_literal: true

require_relative "lib/alpaca/version"

Gem::Specification.new do |spec|
  spec.name = "alpaca-rb"
  spec.version = Alpaca::VERSION
  spec.authors = ["Daniele Pestilli"]
  spec.email = ["byakugan.87@gmail.com"]

  spec.summary = "Modern Ruby client for Alpaca API - Commission-free trading API"
  spec.description = "A comprehensive Ruby gem for interacting with the Alpaca Trading API. " \
                     "Supports market data, trading, account management, and real-time streaming " \
                     "for both paper and live trading."
  spec.homepage = "https://github.com/yourusername/alpaca-rb"
  spec.license = "MIT"
  spec.required_ruby_version = ">= 3.1.0"

  spec.metadata["allowed_push_host"] = "https://rubygems.org"
  spec.metadata["homepage_uri"] = spec.homepage
  spec.metadata["source_code_uri"] = "https://github.com/yourusername/alpaca-rb"
  spec.metadata["changelog_uri"] = "https://github.com/yourusername/alpaca-rb/blob/main/CHANGELOG.md"
  spec.metadata["bug_tracker_uri"] = "https://github.com/yourusername/alpaca-rb/issues"
  spec.metadata["documentation_uri"] = "https://rubydoc.info/gems/alpaca-rb"

  # Specify which files should be added to the gem when it is released.
  # The `git ls-files -z` loads the files in the RubyGem that have been added into git.
  gemspec = File.basename(__FILE__)
  spec.files = IO.popen(%w[git ls-files -z], chdir: __dir__, err: IO::NULL) do |ls|
    ls.readlines("\x0", chomp: true).reject do |f|
      (f == gemspec) ||
        f.start_with?(*%w[bin/ test/ spec/ features/ .git .github appveyor Gemfile])
    end
  end
  spec.bindir = "exe"
  spec.executables = spec.files.grep(%r{\Aexe/}) { |f| File.basename(f) }
  spec.require_paths = ["lib"]

  # Runtime dependencies
  spec.add_dependency "faraday", "~> 2.0"
  spec.add_dependency "faraday-retry", "~> 2.0"

  # Development dependencies
  spec.add_development_dependency "minitest", "~> 5.0"
  spec.add_development_dependency "minitest-reporters", "~> 1.6"
  spec.add_development_dependency "rake", "~> 13.0"
  spec.add_development_dependency "rubocop", "~> 1.21"
  spec.add_development_dependency "vcr", "~> 6.0"
  spec.add_development_dependency "webmock", "~> 3.0"
end
