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
    yearly1 = create(:subscription, plan_type: "yearly", base_cost: 100, currency: "RON", skip_conversion: true)
    yearly2 = create(:subscription, plan_type: "yearly", base_cost: 50, currency: "RON", skip_conversion: true)

    Date.stub :today, Date.new(2025, 8, 1) do
      MonthlyExpense.new_month
    end

    expected_month_year = "August 2025"
    expense = MonthlyExpense.last.reload

    assert_equal expected_month_year, expense.month_name
    assert_in_delta 150.0, expense.total_paid, 0.01
  end

  test "current month gets added the correct converted amount for subscription" do
    Expense.delete_all
    PriceHistory.delete_all
    Subscription.delete_all
    MonthlyExpense.delete_all
    Subscription.reset_callbacks(:commit)

    @month = create(:monthly_expense)
    @subscription = create(:subscription, base_cost: 1000, currency: "USD", skip_conversion: true)
    @subscription.send(:add_subscription_cost)
    @month.reload

    assert_equal 1, @month.expenses.count
    assert_in_delta 3000, @month.total_paid, 1
  end

  test "add_subscription creates a month expense item with the right attributes" do
    PriceHistory.delete_all
    Subscription.delete_all
    @subscription = create(:subscription, expires_on: Date.today, base_cost: 100)

    MonthlyExpense.update_price(@subscription)
    assert_equal @month.expenses.last.name, @subscription.name
  end

  test "add_yearly_subs adds base_costs to current month" do
    Subscription.reset_callbacks(:commit)
    PriceHistory.delete_all
    Subscription.delete_all
    Expense.delete_all
    MonthlyExpense.delete_all

    @month = build(:monthly_expense)
    @month.save!
    yearly = create(:subscription, plan_type: "yearly", cost: 100, currency: "USD")

    MonthlyExpense.add_yearly_subs

    @month.reload

    assert_in_delta 2036, @month.total_paid, 1
  end
end
