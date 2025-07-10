class CurrencyConverter
    EXCHANGE_RATES = {

    "RON" => 0.20,
    "USD" => 0.93,
    "GBP" => 1.17,
    "EUR" => 1.0

    }

    def self.convert(amount, from_currency, to_currency = "EUR")
        return amount if from_currency == to_currency

        from_rate = EXCHANGE_RATES[from_currency.upcase]
        to_rate = EXCHANGE_RATES[to_currency.upcase]

        return amount unless from_rate && to_rate
            eur_value = amount * from_rate
            eur_value * to_rate
    end
end
