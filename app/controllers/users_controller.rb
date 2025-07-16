class UsersController < ApplicationController
    skip_before_action :require_authentication, only: [ :new, :create ]

    def update_currency
        if current_user.update(preferred_currency: params[:user][:preferred_currency])
            Subscription.find_each do |sub|
                new_cost = CurrencyConverter.convert(sub.cost, sub.currency, current_user.preferred_currency)
                sub.update_column(:base_cost, new_cost)
            end
            Item.find_each do |item|
                new_cost = CurrencyConverter.convert(item.value, "RON", current_user.preferred_currency)
                item.update_column(:base_cost, new_cost)
            end
            redirect_back(fallback_location: root_path)
        else
            redirect_back(fallback_location: root_path)
        end
    end

    def new
        @user = User.new
    end

    def create
         @user = User.new(user_params)
         if @user.save
            session[:user_id]=@user.id
            redirect_to subscriptions_path
         else
            render :new, status: :unprocessable_entity
         end
    end

    def edit
    end

    def update
        if current_user.update(user_params)
            redirect_to settings_path, notice: "Updated"
        else
            redirect_to settings_path, alert: "No"
            render :edit, status: :unprocessable_entity
        end
    end

    private

    def user_params
        params.require(:user).permit(:email_address, :password, :user_name)
    end
end
