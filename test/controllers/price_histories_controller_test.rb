require "test_helper"

class PriceHistoriesControllerTest < ActionDispatch::IntegrationTest
  def setup
    @user = create(:user, :usd_currency, email_address: "test_#{SecureRandom.hex(4)}@gmail.com", role: "admin")
    @subscription = create(:subscription)
    @price_history = PriceHistory.create!(subscription: @subscription, price: 20, recorded_on: Date.today+3)
    @valid_history_params ={
      price_history: {
        recorded_on: Date.today,
        price: 100,
        user_observation: "aaaaaaaaaaaaaaaa"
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
    patch subscription_price_history_path(@subscription, @price_history), params: @valid_history_params

    follow_redirect!
    assert_response :success
  end

  test "should not update with invalid params" do
    patch subscription_price_history_path(@subscription, @price_history), params: @invalid_history_params

    assert_redirected_to history_path
    follow_redirect!
  end
end
