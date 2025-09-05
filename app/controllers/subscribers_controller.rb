class SubscribersController < ApplicationController
  before_action :set_subscription, except: [ :subscriber_all, :unsubscribe_all ]

  def toggle
   user = current_user
   subscriber = @subscription.subscribers.find_by(user_id: user.id)

   if subscriber
     subscriber.destroy()
     redirect_to subscription_path(@subscription)
   else
    @subscription.subscribers.create!(user: user)
    redirect_to subscription_path(@subscription)
   end
  end

    def subscriber_all
      if current_user
        Subscription.find_each do |subscription|
          subscription.subscribers.where(user_id: current_user.id).first_or_create
        end
        redirect_to settings_path
      else
        redirect_to new_session_path, alert: "Failed"
      end
    end

  def unsubscribe_all
    if current_user
      current_user.subscribers.destroy_all
      redirect_to settings_path
    else
      redirect_to new_session_path, alert: "Failed"
    end
  end

  def destroy
    subscriber = Subscriber.find_by(user_id: current_user.id, subscription_id: params[:subscription_id])
    if subscriber
      subscriber.destroy
      redirect_to subscription_path(subscriber.subscription)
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
