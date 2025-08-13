class SubscriptionsController < ApplicationController
  before_action :set_subscription, only: %i[ show edit update destroy audit ]

  def index
    @query = Subscription.ransack(params[:q])
    @categories = Subscription.distinct.pluck(:category).compact
    @typologies = Subscription.distinct.pluck(:typology).compact
    @subscriptions = filtered_subscriptions(@query.result(distinct: true))
    @selected_category = params[:category]
    @selected_typology = params[:typology]
    @chart_data = @subscriptions&.group(:category).sum(:base_cost)
    @data = Subscription.includes(:price_histories).map do |sub|
      {
        name: "#{sub.category.humanize} - #{sub.name}",
        data: sub.price_histories.order(:recorded_on).map { |ph| [ ph.recorded_on, ph.price ] }.to_h
      }
    end
  end

  def show
    @price_data = @subscription.price_histories.order(:recorded_on).pluck(:recorded_on, :price).to_h
  end

  def edit; end
  def new; @subscription = Subscription.new; end

  def create
    @subscription = Subscription.new(subscription_params)
    @subscription.convert_monthly
    if @subscription.save
      redirect_to @subscription
    else
      render :new, status: :unprocessable_entity
    end
  end

  def update
    @subscription.assign_attributes(subscription_params)
    @subscription.convert_monthly
    if @subscription.save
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
    params.require(:subscription).permit(:name, :cost, :expires_on, :plan_type, :category, :currency, :typology)
  end

  def filtered_subscriptions(subscriptions)
    return subscriptions unless params[:category].present? && params[:category] != "All Categories"

    subscriptions.where(category: params[:category])
  end
end
