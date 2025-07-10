class CurrencyConverter
    def self.convert(amount, from_currency, to_currency)
        return amount if from_currency == to_currency

        rates = CurrencyApiClient.get_rates(from_currency)
        rate = rates[to_currency.upcase]

        return amount unless rate
        amount*rate
    end
end
