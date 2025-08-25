  class SubscriptionsController < ApplicationController
    before_action :set_subscription, only: %i[ show edit update destroy audit advanced_edit suspend ]

    def index
        @query = Subscription.ransack(params[:q])
        @categories = Subscription.distinct.pluck(:category).compact
        @typologies = Subscription.distinct.pluck(:typology).compact
        @subscriptions = filtered_subscriptions(@query.result)
        @selected_category = params[:category]
        @selected_typology = params[:typology]
        @chart_data = @subscriptions&.group(:category).sum(:base_cost)
      @data = Subscription.includes(:price_histories)
                          .group_by(&:category)
                          .map do |category, subs|
        monthly_totals = subs.flat_map { |sub|
          sub.price_histories.map { |ph| [ ph.recorded_on.beginning_of_month, ph.price ] }
        }.group_by(&:first)

        summed_by_month = monthly_totals.transform_values do |entries|
          entries.map(&:last).sum
        end
        {
          name: category.humanize,
          data: summed_by_month.sort.to_h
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
      if @subscription.save
        redirect_to @subscription
      else
        render :new, status: :unprocessable_entity
      end
    end

    def advanced_edit; end

    def update
      @subscription.assign_attributes(subscription_params)
      @subscription.convert_monthly
      if @subscription.save
        redirect_to @subscription
      else
        render :edit, status: :unprocessable_entity
      end
    end

    def suspend
      @subscription.status = !@subscription.status
      if @subscription.save
        redirect_to subscription_path(@subscription)
      else
        redirect_to subscription_path(@subscription)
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
      params.require(:subscription).permit(:name, :cost, :expires_on, :plan_type, :category, :currency, :typology, :status)
    end

    def filtered_subscriptions(subscriptions)
      return subscriptions unless params[:category].present? && params[:category] != "All Categories"

      subscriptions.where(category: params[:category])
    end

    def update_redirect
      return dashboard_path if request.path.include?("dashboard")

      @subscription
    end
  end
