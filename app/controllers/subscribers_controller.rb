class SubscribersController < ApplicationController
    before_action :set_subscription, except: [ :subscriber_all, :unsubscribe_all ]

    def create
        user = User.find_by(email_address: subscriber_params[:email_address])
        if user
            @subscription.subscribers.where(user_id: user.id).first_or_create
            redirect_to subscription_path(@subscription), notice: "Reusit"
        else
            redirect_to root_path,  alert: "Failed"
        end
    end

    def subscriber_all
        if current_user
            Subscription.find_each do |subscription|
                subscription.subscribers.where(user_id: current_user.id).first_or_create
            end
            redirect_to settings_path, notice: "Te-ai abonat"
        else
            redirect_to new_session_path, alert: "Failed"
        end
    end

    def unsubscribe_all
        if current_user
            current_user.subscribers.destroy_all
            redirect_to settings_path, notice: "Te-ai dezabonat"
        else
            redirect_to new_session_path, alert: "Failed"
        end
    end

    def destroy
        subscriber = Subscriber.find_by(user_id: current_user.id, subscription_id: params[:subscription_id])
        if subscriber
            subscription = subscriber.subscription
            subscriber.destroy
            redirect_to subscription_path(subscription)
        else
            redirect_to new_session_path, alert: "Failed"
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
