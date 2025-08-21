class CurrencyConverter
  def self.convert(amount, from_currency, to_currency, rates: nil)
    return amount if from_currency == to_currency

    if from_currency.nil? || to_currency.nil? || amount.nil?
      Rails.logger.warn("[CurrencyConverter] to_currency is nil. Returning original amount.")
      return amount
    end

    rates ||= CurrencyApiClient.get_rates(from_currency.upcase)
    rate = rates[to_currency.upcase]

    unless rate
      Rails.logger.warn("Missing conversion rate for #{to_currency}")
    end


    return amount unless rate
    amount * rate
  end
end
