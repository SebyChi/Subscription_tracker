require "test_helper"

class ExpensesControllerTest < ActionDispatch::IntegrationTest
  def setup
    @user = create(:user, :usd_currency, email_address: "test_#{SecureRandom.hex(4)}@gmail.com", role: "admin")
    @month = create(:monthly_expense)
    @expense = Expense.create!(monthly_expense: @month, cost: 20, currency: "USD", name: "Digi", paid_on: Date.today, category: "software")
    @valid_expense_params = {
      expense: {
        cost: 30,
        currency: "EUR",
        paid_on: Date.today+3,
        name: "Netflix",
        category: "hard"
      }
    }
    @invalid_expense_params = {
      expense: {
        cost: nil,
        name: "",
        currency: "",
        paid_on: nil
      }
    }
    log_in_as(@user)
  end

  test "should update with the same params" do
    patch monthly_expense_expense_path(@month, @expense), params: @valid_expense_params

    follow_redirect!
    assert_response :success
  end

  test "should not update with invalid params" do
    patch monthly_expense_expense_path(@month, @expense), params: @invalid_expense_params

    assert_redirected_to history_path
    follow_redirect!
  end

  test "destroy deletes subscription and removes its price from the total" do
    assert_difference("Expense.count", -1) do
      delete monthly_expense_expense_path(@month, @expense)
    end

    assert_equal 1980, @month.reload.total_paid
  end

  test "update changes the monthly value" do
    patch monthly_expense_expense_path(@month, @expense), params: @valid_expense_params

    @month.reload
    assert_equal 2010, @month.total_paid
  end
end
