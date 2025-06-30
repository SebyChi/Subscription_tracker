class SubscriptionsController < ApplicationController
  def index
    @subscriptions = Subscription.all
  
  end
  def show
    @subscription = Subscription.find(params[:id])
  end

  def new
    @subscription = Subscription.new
  end

  def create
    @subscription = Subscription.new(subscription_params)
    if @subscription.save
      redirect_to @subscription
    else
      render :new, status: :unprocessable_entity
    end
  end
  private
    def subscription_params
      params.expect(subscription:[:name, :cost])
    end
end
