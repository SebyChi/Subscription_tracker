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
        [ "Other Services", "other_services" ],
        [ "Development & Design", "dev_&_design" ],
        [ "Productivity", "productivity" ],
        [ "Marketing", "marketing" ],
        [ "Others", "others" ],
        [ "Others Clients", "others_clients" ]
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
        [ "EUR", "eur" ],
        [ "USD", "usd" ]
        ]
    end

    def subscription_typology
      [
        [ "Fixed", "fixed" ],
        [ "Variable", "variable" ]
      ]
    end
end
