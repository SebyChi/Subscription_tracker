class UsersController < ApplicationController
    def update_currency
        if current_user.update(preferred_currency: params[:user][:preferred_currency])
            Subscription.set_base_cost(current_user.preferred_currency, Subscription.all)
            Item.set_base_cost(current_user.preferred_currency, Item.all)
            redirect_back(fallback_location: root_path)
        else
            redirect_back(fallback_location: root_path)
        end
    end
end
