require "test_helper"

class PriceHistoryControllerTest < ActionDispatch::IntegrationTest
  def setup
    @user = create(:user, :usd_currency, email_address: "test_#{SecureRandom.hex(4)}@gmail.com")
    @subscription = create(:subscription)
    @price_history = PriceHistory.new(subscription: @subscription, price: 20, recorded_on: Date.today+3)
    @valid_history_params ={
      price_history: {
        recorded_on: Date.today,
        price: 100
      }
    }

    @invalid_history_params ={
      price_history: {
        recorded_on: 20,
        price: 100
      }
    }
    log_in_as(@user)
  end

  test "should update with the right params" do
  end
end
