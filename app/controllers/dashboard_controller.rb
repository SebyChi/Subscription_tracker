class DashboardController < ApplicationController
    def show
      @chart_data = MonthlyExpense.group(:month).sum(:total_paid).sort_by { |month_str, _| Date.strptime(month_str, "%B %Y") }
      @items_count = Item.count
      @subscriptions_count = Subscription.count
      @sum_item = Item.sum(:base_cost).to_f.round(2)
      @subscriptions = Subscription.all
      @sum_subscriptions = 0
      @subscriptions.find_each do |sub|
        @sum_subscriptions += CurrencyConverter.convert(sub.base_cost.to_f, sub.currency, current_user.preferred_currency)
      end
    end

    def settings
    end

    def management
      @users = User.all
    end
end
