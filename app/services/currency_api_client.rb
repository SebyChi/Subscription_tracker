# frozen_string_literal: true

require "httparty"

class CurrencyApiClient
  include HTTParty
  base_uri "https://v6.exchangerate-api.com/v6"

  # Only ever edit this list when you need to support more/fewer currencies
  CODES         = %w[USD EUR RON].freeze
  BASE_CURRENCY = "USD"
  CACHE_TTL     = 24.hours

  def self.get_rates
    Rails.cache.fetch(cache_key, expires_in: CACHE_TTL) do
      raise "Missing EXCHANGE_API_KEY" if api_key.blank?

      resp = get("/#{api_key}/latest/#{BASE_CURRENCY}")
      Rails.logger.debug("Fetched #{resp.code} from ExchangeRate-API")

      if resp.success?
        resp["conversion_rates"].slice(*CODES)
      else
        Rails.logger.error("Exchange API error: #{resp.code}")
        {}
      end
    end
  end

  # Returns the rate to go from `from` → `to`, deriving cross-rates if needed
  def self.rate(from, to)
    return 1.0 if from == to

    rates = get_rates
    from = from.upcase
    to   = to.upcase

    r = if from == BASE_CURRENCY
          rates[to]
    elsif to == BASE_CURRENCY
          1.0 / rates[from] if rates[from]
    else
          # cross: (BASE→to) / (BASE→from)
          rates[to] / rates[from] if rates[to] && rates[from]
    end

    Rails.logger.warn("Missing rate #{from}→#{to}") if r.nil?
    r
  end

  def self.api_key
    Rails.application.credentials.exchange_api_key ||
      ENV["EXCHANGE_API_KEY"]
  end

  def self.cache_key
    "exchange_rates_#{BASE_CURRENCY}"
  end
end
