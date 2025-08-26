class ExpensesController < ApplicationController
  before_action :set_variables, only: %i[ update destroy ]

  def update
    @value = @expense.cost
    if @expense.update(expense_params)
      @month.total_paid += -@value + @expense.cost
      @month.save!
      redirect_back fallback_location: history_path
    else
      redirect_to history_path
    end
  end

  def index
    @month = MonthlyExpense.find(params[:monthly_expense_id])
  end

  def destroy
    @month.total_paid -= @expense.cost
    @month.save!
    @expense.destroy
  end

  private

  def set_variables
    @expense = Expense.find(params[:id])
    @month = MonthlyExpense.find(params[:monthly_expense_id])
  end

  def expense_params
    params.require(:expense).permit(:cost, :name, :paid_on, :currency, :category)
  end
end
