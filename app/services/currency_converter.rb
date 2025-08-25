# app/services/currency_converter.rb
require "net/http"
require "uri"
require "json"

class CurrencyConverter
  BASE_URL = "https://api.frankfurter.app"
  LATEST_PATH = "/latest"
  CACHE_TTL = 24.hours

  # Convert amount from `from_currency` -> `to_currency`.
  # Returns rounded float (2 decimals) or nil on error.
  def self.convert(amount, from_currency, to_currency)
    return amount if [ amount, from_currency, to_currency ].any?(&:nil?)

    from = from_currency.to_s.strip.upcase
    to   = to_currency.to_s.strip.upcase
    cache_key = "currency_rate_#{from}_to_#{to}"

    rate = Rails.cache.fetch(cache_key, expires_in: CACHE_TTL) do
      fetch_rate(from, to)
    end

    unless rate
      Rails.logger.warn("CurrencyConverter: missing rate for #{from} -> #{to}")
      return nil
    end

    (amount.to_f * rate.to_f).round(2)
  end

  private_class_method def self.fetch_rate(from, to)
    uri = URI("#{BASE_URL}#{LATEST_PATH}")
    uri.query = URI.encode_www_form(from: from, to: to)

    json = http_get_json(uri)
    return nil unless json.is_a?(Hash)

    rate = json.dig("rates", to)
    rate&.to_f
  rescue StandardError => e
    Rails.logger.debug("CurrencyConverter.fetch_rate error: #{e.class}: #{e.message}")
    nil
  end

  private_class_method def self.http_get_json(uri)
    Net::HTTP.start(uri.host, uri.port, use_ssl: uri.scheme == "https", read_timeout: 5) do |http|
      req = Net::HTTP::Get.new(uri)
      res = http.request(req)
      if res.is_a?(Net::HTTPSuccess)
        JSON.parse(res.body)
      else
        Rails.logger.debug("CurrencyConverter: HTTP #{res.code} for #{uri}")
        nil
      end
    end
  end
end
