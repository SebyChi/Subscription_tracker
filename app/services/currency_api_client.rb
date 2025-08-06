require "httparty"

class CurrencyApiClient
  include HTTParty

  base_uri "https://v6.exchangerate-api.com/v6"

  def self.get_rates(base_currency = "USD")
    cache_key = "exchange_rates_#{base_currency.upcase}"

    Rails.cache.fetch(cache_key, expires_in: 6.hours) do
      puts "Fetching rates for #{base_currency}"
      api_key = Rails.application.credentials[:exchange_api_key] || ENV["RAILS_ENV"]
      puts "API key present: #{!api_key.blank?}"

      raise "Missing EXCHANGE_API_KEY" if api_key.blank?

      response = get("/#{api_key}/latest/#{base_currency}")

      Rails.logger.debug("Request URL: #{base_uri}/#{api_key}/latest/#{base_currency}")
      Rails.logger.debug("Response code: #{response.code}")
      Rails.logger.debug("Response body: #{response.body}")

      if response.success?
        response.parsed_response["conversion_rates"]
      else
        Rails.logger.error("Exchange API Error: #{response.code}")
        {}
      end
    end
  end
end
