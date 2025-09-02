class Subscription < ApplicationRecord
  validates :name, :cost, :expires_on, :plan_type, :category, :currency, :typology, presence: true
  validates :cost, numericality: { greater_than_or_equal_to: 0 }
  validates :status, inclusion: { in: [ true, false ] }
  validates :user_observation, length: { maximum: 500 }, allow_blank: true
  attribute :status, :boolean, default: true

  has_many :subscribers, dependent: :destroy
  has_many :users, through: :subscribers
  has_many :price_histories, dependent: :destroy
  has_one_attached :featured_image

  has_paper_trail

  attr_accessor :skip_conversion

  after_commit :add_subscription_cost, on: [ :create ]
  after_commit :set_price, on: [ :create ]
  after_update :record_price_change
  after_update :update_variable
  before_validation :convert_monthly, unless: -> { skip_conversion }

  def self.ransackable_attributes(auth_object = nil)
    [ "name", "cost", "expires_on", "category", "plan_type", "currency", "typology", "base_cost", "status" ]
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
      if subscription.typology == "fixed" && subscription.status == true
        MonthlyExpense.update_price(subscription)
        subscription.renew!
      elsif subscription.typology == "variable"
        subscription.price_renewal
      end
    end
  end

  def renew!
    new_date = case plan_type
    when "monthly" then expires_on + 1.month
    when "yearly"  then expires_on + 1.year
    end
    update_column(:expires_on, new_date) if new_date
  end

  def convert_monthly
    case self.plan_type
    when "yearly"
      self.base_cost = self.cost.to_f / 12
      self.base_cost = CurrencyConverter.convert(self.base_cost, self.currency, "RON")
    when "monthly"
      self.base_cost = CurrencyConverter.convert(self.cost, self.currency, "RON")
    end
  end

  def notify_users
    subscribers.includes(:user).find_each do |subscriber|
      SubscriptionMailer.with(subscription: self, user: subscriber.user).is_expiring.deliver_later
    end
  end

  def price_renewal
    users.where(role: [ "admin", "contributor" ]).find_each do |user|
      SubscriptionMailer.with(subscription: self, user: user).renew_price.deliver_later
    end
  end

  def on_status_active
    MonthlyExpense.update_price(self)
    self.sets_expires_on
  end

  private

  def add_subscription_cost
    MonthlyExpense.update_price(self)
    Subscription.renew_subscription
  end

  def record_price_change
    if saved_change_to_cost?
      self.price_histories.create!(
        price: base_cost,
        recorded_on: Date.today,
        user_observation: user_observation || "none"
      )
    end
  end

  def set_price
    self.price_histories.create!(
      price: CurrencyConverter.convert(self.cost, self.currency, "RON"),
      recorded_on: Date.today,
      user_observation: user_observation || "none"
    )
  end

  def update_variable
    if self.typology == "variable" && self.expires_on <= Date.today && self.status == true
      self.renew!
      MonthlyExpense.update_price(self)
    end
  end

  def sets_expires_on
    case self.plan_type
    when "monthly"
      self.expires_on = Date.today + 1.month
    when "yearly"
      self.expires_on = Date.today + 1.year
    end
  end
end
