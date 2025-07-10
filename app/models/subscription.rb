class Subscription < ApplicationRecord
    validates :name, presence: true
    validates :cost, presence: true
    validates :expires_on, presence: true
    validates :plan_type, presence: true
    validates :category, presence: true
    validates :currency, presence: true

    has_many :subscribers, dependent: :destroy
    has_many :users, through: :subscribers

    has_one_attached :featured_image

    has_paper_trail


    def self.set_base_cost (preferred_currency, subscriptions)
        subscriptions.each do |sub|
            sub.base_cost = CurrencyConverter.convert(sub.cost, sub.currency, preferred_currency)
            sub.save!
        end
    end

    def self.calculate_base_cost (preferred_currency, subscription)
        subscription.base_cost = CurrencyConverter.convert(subscription.cost, subscription.currency, preferred_currency)
        subscription.save!
    end

    def self.ransackable_attributes(auth_object = nil)
        [ "name", "cost", "expires_on", "category", "plan_type", "currency" ]
    end

    def self.ransackable_associations(auth_object = nil)
        [ "versions" ]
    end


    def self.subscription_expiring
         where("expires_on <= ?", Date.today + 5).find_each do |subscription|
            subscription.notify_users
         end
    end

    def self.renew_subscription
      where("expires_on = ?", Date.today).find_each do |subscription|
            subscription.renew!
      end
    end

    def renew!
        if plan_type == "weekly"
            update!(expires_on: expires_on + 1.week)
        elsif plan_type == "monthly"
            update!(expires_on: expires_on + 1.month)
        elsif plan_type == "yearly"
            update!(expires_on: expires_on+ 1.year)

        end
    end

    def self.monthly_subscription (subscriptions)
        monthly_costs = subscriptions.map do |sub|
        case sub.plan_type
        when "weekly"
            sub.base_cost.to_f * 4.35
        when "yearly"
            sub.base_cost.to_f / 12
        when "monthly"
            sub.base_cost.to_f
        else
            0
        end
    end

      return 0 if monthly_costs.empty?

      monthly_costs.sum.round(2)
  end



    def notify_users
        users.find_each do |user|
        SubscriptionMailer.with(subscription: self, user: user).is_expiring.deliver_later
        end
    end
end
