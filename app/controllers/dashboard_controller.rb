class DashboardController < ApplicationController
    def show
        @items_count = Item.count
        @subscriptions_count = Subscription.count
        @sum_item = Item.sum(:base_cost).round(2)
        @subscriptions = Subscription.all
        @sum_subscriptions = Subscription.sum(:base_cost)
    end

    def settings
    end

    def management
      @users = User.all
    end
end
