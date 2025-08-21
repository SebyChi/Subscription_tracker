class DashboardController < ApplicationController
  def show
    @chart_data = MonthlyExpense.group(:month_name).sum(:total_paid).sort_by { |month_str, _| Date.strptime(month_str, "%B %Y") }
    @sum_subscriptions = MonthlyExpense.last&.total_paid
  end

  def settings; end

  def history_management
    @subscriptions = Subscription.all
    @months = MonthlyExpense.all
  end

  def management
    @users = User.all
  end

  private

  def filtered_months(months)
    return months unless params[:month_name].present? && params[:category] != "All Months"

    months.where(month_name: params[:month_name])
  end
end
