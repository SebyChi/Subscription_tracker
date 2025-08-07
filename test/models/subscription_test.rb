require "test_helper"

class SubscriptionTest < ActiveSupport::TestCase
  include ActiveJob::TestHelper
  include ActionMailer::TestHelper
  def setup
    @subscription = build(:subscription, cost: 100, currency: "RON", base_cost: 100)
    @month = create(:monthly_expense)
  end

  test "is valid with all attributes" do
      assert @subscription.valid?
  end

  test "is invalid without name" do
      @subscription.name = nil
      assert_not @subscription.valid?
  end

  test "is invalid without cost" do
      @subscription.cost = nil
      assert_not @subscription.valid?
  end

  test "is invalid without typology" do
    @subscription.typology = nil
    assert_not @subscription.valid?
  end

  test "is invalid without expires_on" do
      @subscription.expires_on = nil
      assert_not @subscription.valid?
  end

  test "is invalid without plan_type" do
      @subscription.plan_type = nil
      assert_not @subscription.valid?
  end

  test "in invalid without category" do
      @subscription.category = nil
      assert_not @subscription.valid?
  end

  test "is invalid without currency" do
      @subscription.currency = nil
      assert_not @subscription.valid?
  end

  test "calculate_base_cost converts cost to preferred currency" do
      preferred_currency = "EUR"
      @subscription.cost = 190
      test_rates = { "EUR" => 0.21 }
      Subscription.calculate_base_cost(preferred_currency, @subscription, rates: test_rates)
      assert_equal 39.9, @subscription.base_cost
  end

  test "ransackable attributes" do
      expected_attributes = [
          "name", "cost", "expires_on", "category",
          "plan_type", "currency", "typology",
          "base_cost"
      ]
      assert_equal expected_attributes, Subscription.ransackable_attributes
  end

  test "ransackable associations" do
      expected_associations = [ "versions" ]
      assert_equal expected_associations, Subscription.ransackable_associations
  end

  test "subscription_expiring notifies users" do
    user = create(:user)
    @subscription.users << user
    @subscription.expires_on = Date.today + 3
    @subscription.save!

    assert_enqueued_jobs 1, only: ActionMailer::MailDeliveryJob do
      @subscription.notify_users
    end
  end

test "subscription with variable typology sends renew_price email" do
  user = create(:user)
  @subscription.users << user
  @subscription.update!(expires_on: Date.today, typology: "variable")

  assert_enqueued_jobs 1, only: ActionMailer::MailDeliveryJob do
    @subscription.price_renewal
  end
end


  test "renew! update expires_on with correct interval for monthly plan type" do
      @subscription.plan_type = "monthly"
      old_date = Date.today
      @subscription.expires_on = old_date
      @subscription.save!
      @subscription.renew!

      assert_equal old_date + 1.month, @subscription.expires_on
  end

  test "renew! update expires_on with correct interval for yearly plan type" do
      @subscription.plan_type = "yearly"
      old_date = Date.today
      @subscription.expires_on = old_date
      @subscription.save!
      @subscription.renew!

      assert_equal old_date + 1.year, @subscription.expires_on
  end

  test "renew_subscription calls renew! on subscriptions expiring today" do
    Subscription.skip_callback(:commit, :after, :check_renewal)
    @subscription.expires_on = Date.today
    @subscription.base_cost=100
    @subscription.save!

    Subscription.any_instance.expects(:renew!).once

    Subscription.renew_subscription
  end

  test "monthly_subscription returns the correct monthly costs" do
      yearly_sub = Subscription.new(plan_type: "yearly", base_cost: 120)
      monthly_sub = Subscription.new(plan_type: "monthly", base_cost: 15)
      daily_sub = Subscription.new(plan_type: "daily", base_cost: 5)

      subscriptions = [ yearly_sub, monthly_sub, daily_sub ]

      expected_yearly = 120 / 12
      expected_monthly = 15
      expected_unknown = 0

      expected_total = (expected_yearly + expected_monthly + expected_unknown).round(2) # 68.5

      actual_total = Subscription.monthly_subscription(subscriptions)

      assert_equal expected_total, actual_total
  end

  test "monthly_subscription returns 0 for empty subscriptions" do
      actual_total = Subscription.monthly_subscription([])
      assert_equal 0, actual_total
  end
end
