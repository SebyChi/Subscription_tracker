class DashboardController < ApplicationController
  before_action :redirect_admin?, only: %i[ history_management management ]
  def show
    @chart_data = MonthlyExpense.group(:month_name).sum(:total_paid).sort_by { |month_str, _| Date.strptime(month_str, "%B %Y") }
    @month =  MonthlyExpense.find_by(month_name: Date.today.strftime("%B %Y"))
  end

  def settings; end

  def history_management
    @subscriptions = Subscription.all
    @months = MonthlyExpense.all
  end

  def management
    @users = User.all
    @subscriptions = Subscription.all
  end

  private

  def filtered_months(months)
    return months unless params[:month_name].present? && params[:category] != "All Months"

    months.where(month_name: params[:month_name])
  end

  def redirect_admin?
    redirect_to dashboard_path unless current_user.admin?
  end
end
