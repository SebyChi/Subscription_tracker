class PriceHistoriesController < ApplicationController
  def update
    @price_history = PriceHistory.find(params[:id])
    if @price_history.update(price_history_params)
      redirect_back fallback_location: history_path
    else
      redirect_to history_path
    end
  end

  def index
    @subscription = Subscription.find(params[:subscription_id])
  end

  private

  def price_history_params
    params.require(:price_history).permit(:recorded_on, :price, :user_observation)
  end
end
