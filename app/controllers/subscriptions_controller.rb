class SubscriptionsController < ApplicationController
  before_action :set_subscription, only: %i[ show edit update destroy ]

  allow_unauthenticated_access only: %i[index show]


  def index
    @subscriptions = Subscription.all
    @q = Subscription.ransack(params[:q])
    @categories = Subscription.distinct.pluck(:category).compact
    @subscriptions = @q.result(distinct: true).order(:name)

    if params[:category].present? && params[:category] != "All Categories"
      @subscriptions = @subscriptions.where(category: params[:category])
    end
    @sum = Subscription.monthly_subscription(@subscriptions)
  end

  def show
  end

  def new
    @subscription = Subscription.new
  end

  def create
    @subscription = Subscription.new(subscription_params)
    Subscription.calculate_base_cost(current_user.preferred_currency, @subscription)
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
      Subscription.calculate_base_cost(current_user.preferred_currency, @subscription)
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
      params.require(:subscription).permit(:name, :cost, :expires_on, :plan_type, :category, :currency, :featured_image)
    end
end
