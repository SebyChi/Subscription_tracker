class ExpensesController < ApplicationController
  def update
    @expense = Expense.find(params[:id])
    if @expense.update(expense_params)
      redirect_back fallback_location: history_path
    else
      redirect_to history_path
    end
  end

  def index
    @month = MonthlyExpense.find(params[:monthly_expense_id])
  end

  def destroy
  end

  private

  def expense_params
    params.require(:expense).permit(:cost, :name, :paid_on, :currency)
  end
end
