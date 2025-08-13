class DashboardController < ApplicationController
  def show
    @chart_data = MonthlyExpense.group(:month_name).sum(:total_paid).sort_by { |month_str, _| Date.strptime(month_str, "%B %Y") }
    @sum_subscriptions = 0
    Subscription.all.find_each do |sub|
      @sum_subscriptions += CurrencyConverter.convert(sub.base_cost.to_f, sub.currency, current_user.preferred_currency)
    end
  end

  def settings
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
