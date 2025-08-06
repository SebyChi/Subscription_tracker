module SubscriptionsHelper
    def subscription_category
        [
        [ "Software", "software" ],
        [ "Cloud Services", "cloud_services" ],
        [ "APIs / Developer Tools", "apis_dev_tools" ],
        [ "Productivity Tools", "productivity_tools" ],
        [ "Monitoring & Security", "monitoring_security" ],
        [ "Licensing & Keys", "licensing_keys" ],
        [ "Communication", "communication" ],
        [ "DevOps / CI/CD", "devops_ci_cd" ],
        [ "CRM & Marketing", "crm_marketing" ],
        [ "Other Services", "other_services" ]
        ]
    end

    def subscription_type
        [
        [ "Monthly", "monthly" ],
        [ "Yearly", "yearly" ]
        ]
    end

    def subscription_currency
        [
        [ "RON", "ron" ],
        [ "EUR", "eur" ],
        [ "USD", "usd" ],
        [ "GBP", "gbp" ]
        ]
    end

    def subscription_typology
      [
        [ "Fixed", "fixed" ],
        [ "Variable", "variable" ]
      ]
    end
end
