  class SubscriptionsController < ApplicationController
    require "csv"
    before_action :set_subscription, only: %i[ show edit update destroy audit advanced_edit suspend ]

    def export_csv
      @subscriptions = Subscription.all
      csv_data = CSV.generate(headers: true) do |csv|
        csv << [ "ID", "Name", "Category", "Expire date", "Price", "Typology", "Status" ]
        @subscriptions.each do |sub|
          price = "#{sub.cost} #{sub.currency.upcase} #{sub.plan_type}"
          status_text = I18n.t("subscriptions.status.#{sub.status.to_s.downcase}")
          csv << [ sub.id, sub.name, sub.category, sub.expires_on, price, sub.typology.humanize, status_text ]
        end
      end
      send_data csv_data, filename: "Subscriptions.csv"
    end

    def index
        @query = Subscription.ransack(params[:q])
        @categories = Subscription.distinct.pluck(:category).compact
        @typologies = Subscription.distinct.pluck(:typology).compact
        @subscriptions = filtered_subscriptions(@query.result)
        @selected_category = params[:category]
        @selected_typology = params[:typology]
        @chart_data = @subscriptions&.group(:category).sum(:base_cost)
        @chart_data = @chart_data.transform_keys { |key| key.to_s.humanize }
        @data = SubscriptionData.build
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
      if params[:from_dashboard]
        @subscription.save
        redirect_to dashboard_path
      elsif @subscription.save
        redirect_to @subscription
      else
        render :edit, status: :unprocessable_entity
      end
    end

    def suspend
      @subscription.status = !@subscription.status
      @subscription.on_status_active unless @subscription.status == false
      @subscription.save
      redirect_to subscription_path(@subscription)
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
      params.require(:subscription).permit(:name, :cost, :expires_on, :plan_type, :category, :currency, :typology, :status, :user_observation)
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
