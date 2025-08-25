require "test_helper"

class SubscriptionTest < ActiveSupport::TestCase
  include ActiveJob::TestHelper
  include ActionMailer::TestHelper
  def setup
    @subscription = build(:subscription, cost: 100, currency: "usd", base_cost: 100)
    @month = create(:monthly_expense)
  end

  test "is valid with all attributes" do
      assert @subscription.valid?
  end

  test "is invalid without status" do
    @subscription.status = nil
    assert_not @subscription.valid?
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

  test "ransackable attributes" do
      expected_attributes = [
          "name", "cost", "expires_on", "category",
          "plan_type", "currency", "typology",
          "base_cost", "status"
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
      Subscription.delete_all
      @subscription = create(:subscription, plan_type: "monthly", expires_on: Date.today)
      old_date = Date.today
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
    Subscription.delete_all
    Subscription.skip_callback(:commit, :after, :check_renewal)
    @subscription = create(:subscription, expires_on: Date.today, typology: "fixed", base_cost: 100)

    Subscription.any_instance.expects(:renew!).once

    Subscription.renew_subscription
      ensure
    Subscription.set_callback(:commit, :after, :check_renewal)
  end

  test "variable subscriptions dont trigger renew on renew_subscription" do
    Subscription.delete_all
    Subscription.skip_callback(:commit, :after, :check_renewal)
    @subscription = create(:subscription, expires_on: Date.today, typology: "variable", base_cost: 100)

    Subscription.any_instance.expects(:renew!).never

    Subscription.renew_subscription
      ensure
    Subscription.set_callback(:commit, :after, :check_renewal)
  end

  test "convert monthly calculates cost correctly for monthly" do
    @subscription.plan_type = "monthly"
    @subscription.cost = 100
    @subscription.currency = "USD"

    CurrencyApiClient.stub :get_rates, { "RON" => 4.3543 } do
      @subscription.convert_monthly
    end

    assert_in_delta @subscription.base_cost, 435, 1
  end

  test "convert monthly calculates cost correcty for yearly" do
    @subscription.plan_type = "yearly"
    @subscription.cost = 52
    @subscription.currency = "USD"

    CurrencyApiClient.stub :get_rates, { "RON" => 4.35 } do
      @subscription.convert_monthly
    end
      assert_in_delta 18.85, @subscription.base_cost, 0.05
  end
end
