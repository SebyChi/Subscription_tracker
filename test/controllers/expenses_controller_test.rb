require "test_helper"

class ExpensesControllerTest < ActionDispatch::IntegrationTest
  def setup
    @user = create(:user, :usd_currency, email_address: "test_#{SecureRandom.hex(4)}@gmail.com")
    @month = create(:monthly_expense)
    @expense = Expense.create!(monthly_expense: @month, cost: 20, currency: "USD", name: "Digi", paid_on: Date.today)
    @valid_expense_params = {
      expense: {
        cost: 30,
        currency: "EUR",
        paid_on: Date.today+3,
        name: "Netflix"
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
end
