class ExpensesController < ApplicationController
  require "csv"
  before_action :set_variables, only: %i[ update destroy ]
  before_action :block_user

  def export_csv
    @month = MonthlyExpense.find(params[:monthly_expense_id])
    @expenses = @month.expenses
    csv_data = CSV.generate(headers: true) do |csv|
      csv<<[ "#{@month.month_name}" ]
      csv<<[]
      csv<<[ "ID", "Name", "Cost", "Category", "Paid on" ]
      @expenses.each do |expense|
        csv<<[ expense.id, expense.name, expense.cost, expense.category, expense.paid_on ]
      end
    end
    filename = "#{@month.month_name.parameterize}_expenses.csv"
    send_data csv_data, filename: filename
  end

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

  def block_user
    redirect_to dashboard_path unless current_user.has_permissions?
  end
end
