class UsersController < ApplicationController
    skip_before_action :require_authentication, only: [ :new, :create ]

    def update_currency
        if current_user.update(preferred_currency: params[:user][:preferred_currency])
            Subscription.set_base_cost(current_user.preferred_currency, Subscription.all)
            Item.set_base_cost(current_user.preferred_currency, Item.all)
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
