require "test_helper"

class ExpenseTest < ActiveSupport::TestCase
  def setup
    @month = create(:monthly_expense)
    @expense_item = Expense.new(monthly_expense: @month, name: "Sebi",  cost: 20, paid_on: Date.today, currency: "USD", category: "software")
  end

  test "is valid with all attributes" do
    assert @expense_item.valid?
  end

  test "is invalid without name" do
    @expense_item.name = nil
    assert_not @expense_item.valid?
  end

  test "is invalid without cost" do
    @expense_item.name = nil
    assert_not @expense_item.valid?
  end

  test "is invalid without paid_on" do
    @expense_item.paid_on = nil
    assert_not @expense_item.valid?
  end

  test "is invalid without currency" do
    @expense_item.currency = nil
    assert_not @expense_item.valid?
  end

  test "is invalid without category" do
    @expense_item.category = nil
    assert_not @expense_item.valid?
  end
end
