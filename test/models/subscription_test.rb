require "test_helper"

class SubscriptionTest < ActiveSupport::TestCase
  include ActiveJob::TestHelper
  include ActionMailer::TestHelper
  def setup
    @subscription = build(:subscription, cost: 100, currency: "usd", base_cost: 100)
    @month = create(:monthly_expense)
    Subscription.delete_all
    Subscription.reset_callbacks(:commit)
  end

  def teardown
    Subscription.set_callback(:commit, :after, :add_subscription_cost)
  end

  test "is valid with all attributes" do
      assert @subscription.valid?
  end

  test "is valid when user_observation is 500 characters or less" do
    @subscription.user_observation = "a" * 500
    assert @subscription.valid?
  end

  test "is invalid when user_observation is 501 characters or longer" do
    @subscription.user_observation = "a" * 501
    assert_not @subscription.valid?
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
  user = create(:user, role: "admin")
  @subscription.users << user
  @subscription.update!(expires_on: Date.today, typology: "variable")

  assert_enqueued_jobs 1, only: ActionMailer::MailDeliveryJob do
    @subscription.price_renewal
  end
end


  test "renew! update expires_on with correct interval for monthly plan type" do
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
    @subscription = create(:subscription, expires_on: Date.today, typology: "fixed", base_cost: 100)

    Subscription.any_instance.expects(:renew!).once

    Subscription.renew_subscription
      ensure
  end

  test "variable subscriptions dont trigger renew on renew_subscription" do
    @subscription = create(:subscription, expires_on: Date.today, typology: "variable", base_cost: 100)

    Subscription.any_instance.expects(:renew!).never

    Subscription.renew_subscription
      ensure
  end

  test "convert monthly calculates cost correctly for monthly" do
    subscription = create(:subscription, plan_type: "monthly", cost: 100, currency: "USD")

    CurrencyConverter.stub :fetch_rate, 4.35 do
      subscription.convert_monthly
    end

    assert_in_delta subscription.base_cost, 435, 1
  end

  test "convert monthly calculates cost correcty for yearly" do
    subscription = create(:subscription, plan_type: "yearly", cost: 52, currency: "USD")

    CurrencyConverter.stub :fetch_rate, 4.35 do
      subscription.convert_monthly
    end
      assert_in_delta 18.85, subscription.base_cost, 0.05
  end

  test "add_subscription_cost triggers MonthlyExpense.update_price only once" do
    Subscription.set_callback(:commit, :after, :add_subscription_cost)
    subscription = build(:subscription)
    MonthlyExpense.expects(:update_price).once

    subscription.save!
  end

  test "record_price_change creates price history only when base_cost changes" do
    @subscription.save!
    @subscription.cost += 10
    @subscription.save!

    assert_equal 1, @subscription.price_histories.count
  end

  test "record_price_history doesnt create a record when another value changes" do
    @subscription.save!
    @subscription.name = "name"
    @subscription.save!

    assert_equal 0, @subscription.price_histories.count
  end

  test "update_variable triggers renew and update_price when conditions are met" do
    Subscription.set_callback(:commit, :after, :add_subscription_cost)
    MonthlyExpense.expects(:update_price).once

    subscription = build(:subscription, typology: "variable", cost: 10, expires_on: Date.today)
    subscription.cost += 100
    subscription.save!
  end

  test "on_status_active adds sub to month and updates it expiery date" do
    @test_sub = create(:subscription, name: "Test", expires_on: Date.today)
    assert_difference("Expense.count", 1) do
      @test_sub.on_status_active
    end

    assert_equal Date.today+1.month, @test_sub.expires_on
  end
end
