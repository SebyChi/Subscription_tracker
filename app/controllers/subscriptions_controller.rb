class SubscriptionsController < ApplicationController
  before_action :set_subscription, only: %i[ show edit update destroy ]

  allow_unauthenticated_access only: %i[index show]

  def index
    @subscriptions = Subscription.all
    @sum = Subscription.sum(:cost)
    @q = Subscription.ransack(params[:q])
    @subscriptions = @q.result(distinct: true).order(:name)
    @categories = Subscription.distinct.pluck(:category).compact
  end

  def show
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

  def edit
  end

  def update
    if @subscription.update(subscription_params)
      redirect_to @subscription
    else
      render :edit, status: :unprocessable_entity
    end
  end

   def destroy
    @subscription.destroy
    redirect_to subscriptions_path
  end


  private

    def set_subscription
      @subscription = Subscription.find(params[:id])
    end

    def subscription_params
      params.require(:subscription).permit(:name, :cost, :expires_on, :plan_type, :category)
    end
end
