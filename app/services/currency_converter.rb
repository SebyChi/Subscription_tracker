class CurrencyConverter
  def self.convert(amount, from_currency, to_currency, rates: nil)
    return amount if from_currency == to_currency

    if to_currency.nil?
      Rails.logger.warn("[CurrencyConverter] to_currency is nil. Returning original amount.")
      return amount
    end

    rates ||= CurrencyApiClient.get_rates(from_currency)

    rate = rates[to_currency.upcase]

    return amount unless rate
    amount * rate
  end
end
