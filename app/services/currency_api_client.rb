  require "httparty"

class CurrencyApiClient
  include HTTParty


  base_uri "https://v6.exchangerate-api.com/v6"

 def self.get_rates(base_currency = "USD")
  api_key = ENV["EXCHANGE_API_KEY"]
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
