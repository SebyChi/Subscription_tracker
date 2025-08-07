require "test_helper"

class MonthlyExpenseTest < ActiveSupport::TestCase
  def setup
    @month = create(:monthly_expense)
    @month2 = MonthlyExpense.create(month: "August")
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
    @month.month = nil
    assert_not @month.valid?
  end

  test "new month created a month with the correct name and year" do
    Date.stub :today, Date.new(2025, 8, 1) do
      MonthlyExpense.new_month
    end
    expected_month_year = Date.today.strftime("%B %Y")
    assert_equal MonthlyExpense.last.month, expected_month_year
    assert_equal MonthlyExpense.last.total_paid, 0
  end


  test "current month gets added the correct amount for subscription" do
    @subscription.expires_on = Date.today
    @subscription.base_cost = 100
    @subscription.save!
    @month.total_paid = 0
    @month.save!
    Subscription.renew_subscription
    @month.reload
    assert_equal @month.total_paid, 100
  end
end
