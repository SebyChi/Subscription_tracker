class SubscribersController < ApplicationController
    allow_unauthenticated_access
    before_action :set_subscription, except: [ :subscriber_all ]

    def create
        user = User.find_by(email_address: subscriber_params[:email_address])
        if user
            @subscription.subscribers.where(user_id: user.id).first_or_create
            redirect_to root_path, notice: "Reusit"
        else
            redirect_to root_path,  alert: "Login first"
        end
    end

    def subscriber_all
        if current_user
            Subscription.find_each do |subscription|
                subscription.subscribers.where(user_id: current_user.id).first_or_create
            end
            redirect_to subscriptions_path, notice: "Te-ai abonat"
        else
            redirect_to subscriptions_path, alert: "Login first"
        end
    end

    private

    def set_subscription
        @subscription = Subscription.find(params[:subscription_id])
    end

    def subscriber_params
        params.require(:subscriber).permit(:email_address)
    end
end
