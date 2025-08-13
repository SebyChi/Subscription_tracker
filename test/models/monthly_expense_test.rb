require "test_helper"

class MonthlyExpenseTest < ActiveSupport::TestCase
  def setup
    @month = create(:monthly_expense)
    @month2 = MonthlyExpense.create(month_name: "August")
    @subscription = create(:subscription)
  end

  test "is valid with attributes" do
    assert @month.valid?
  end

  test "total paid starts with 0" do
    assert_equal @month2.total_paid, 0
  end

  test "total paid doesnt get overwritten by creation" do
    @month2.total_paid = 100
    assert_equal @month2.total_paid, 100
  end

  test "is invalid without price" do
    @month.total_paid = nil
    assert_not @month.valid?
  end

  test "is invalid without month" do
    @month.month_name = nil
    assert_not @month.valid?
  end

  test "creates a new month with correct name/year and sums yearly subscription costs" do
    MonthlyExpense.delete_all

    yearly1 = create(:subscription, plan_type: "yearly", base_cost: 100, currency: "RON")
    yearly2 = create(:subscription, plan_type: "yearly", base_cost: 50, currency: "RON")

    Date.stub :today, Date.new(2025, 8, 1) do
      MonthlyExpense.new_month
    end

    expected_month_year = "August 2025"
    expense = MonthlyExpense.last.reload

    assert_equal expected_month_year, expense.month_name
    assert_equal 150.0, expense.total_paid
  end

  test "current month gets added the correct converted amount for subscription" do
    MonthlyExpense.delete_all
    @month = MonthlyExpense.create!(month_name: Date.today.strftime("%B %Y"))
    @subscription.expires_on = Date.today
    @subscription.base_cost = 100
    @subscription.currency = "USD"
    @subscription.save!

    @month.total_paid = 0
    @month.save!

    Rails.cache.clear

    CurrencyConverter.stub(:convert, ->(amount, _, _) { amount * 0.9 }) do
      Subscription.renew_subscription
    end

    @month.reload
    assert_equal 90, @month.total_paid
  end
end
