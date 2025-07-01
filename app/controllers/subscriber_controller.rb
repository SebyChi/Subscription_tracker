class SubscriberController < ApplicationController
  allow_unauthenticated_access
  before_action :set_subscription

  def create
      @subscription.subscribers.where(subscribers_params).first_or_create
      redirect_to @subscription, notice: "Abonare reusita"
  end
  private

    def set_subscription
      @subscription = Subscription.find(params[:id])
    end
    def subscribers_params
      params.expect(subscriber: [ :email ])
    end
end
