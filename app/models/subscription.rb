class Subscription < ApplicationRecord
  validates :name, :cost, :expires_on, :plan_type, :category, :currency, :typology, presence: true
  validates :cost, numericality: { greater_than_or_equal_to: 0 }

  has_many :subscribers, dependent: :destroy
  has_many :users, through: :subscribers
  has_one_attached :featured_image

  has_paper_trail

  after_commit :check_renewal, on: :create

  def self.ransackable_attributes(auth_object = nil)
    [ "name", "cost", "expires_on", "category", "plan_type", "currency", "typology", "base_cost" ]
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
    where("expires_on = ?", Date.current).find_each do |subscription|
      subscription.renew!
      MonthlyExpense.update_price(subscription)
      if subscription.typology == "variable"
        subscription.price_renewal
      end
    end
  end

  def self.calculate_base_cost (preferred_currency, subscription, rates: nil)
    subscription.base_cost = CurrencyConverter.convert(subscription.cost, subscription.currency, preferred_currency, rates: rates)
  end

  def renew!
    new_date = case plan_type
    when "monthly" then expires_on + 1.month
    when "yearly"  then expires_on + 1.year
    end
    update!(expires_on: new_date) if new_date
  end

  def self.monthly_subscription (subscriptions)
    monthly_costs = subscriptions.map do |sub|
    case sub.plan_type
    when "yearly"   then sub.base_cost.to_f / 12
    when "monthly"  then sub.base_cost.to_f
    else 0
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

  def price_renewal
    users.find_each do |user|
      SubscriptionMailer.with(subscription: self, user: user).renew_price.deliver_later
    end
  end

  private
  def check_renewal
    Subscription.renew_subscription
  end
end
