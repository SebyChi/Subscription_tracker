require "test_helper"

class DashboardControllerTest < ActionDispatch::IntegrationTest
  def setup
    @item = items(:one)
    @subscription = subscriptions(:one)
    @user = User.create!(
      user_name: "Seby",
      email_address: "test_#{SecureRandom.hex(4)}@example.com",
      password: "securepassword",
      password_confirmation: "securepassword",
      preferred_currency: "USD"
    )

    post session_path, params: {
      email_address: @user.email_address,
      password: "securepassword"
    }
  end

  test "should get dashboard page show" do
    get dashboard_path
    assert_response :success
    assert_template :show
  end

  test "should assign total item count" do
    get dashboard_path

    assert_equal Item.count, assigns(:items_count)
  end

  test "should assign total subscription count" do
    get dashboard_path

    assert_equal Subscription.count, assigns(:subscriptions_count)
  end

  test "should calculate the base cost of all items" do
    get dashboard_path

    expected_cost = Item.sum(:base_cost).round(2)

    assert_equal expected_cost, assigns(:sum_item)
  end

  test "should calculate the base cost of all subscriptions" do
    get dashboard_path

    expected_val = Subscription.monthly_subscription(Subscription.all)

    assert_equal expected_val, assigns(:sum_subscriptions)
  end

  test "should take me to settings page" do
    get settings_path

    assert_response :success

    assert_match "Settings", response.body
  end
end
