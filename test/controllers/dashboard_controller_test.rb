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

  test "should take user to management" do
    get user_management_path
    assert_response :success
  end

  test "management has all users" do
    user1 = User.create!(user_name: "Test1", email_address: "test1@example.com",
      role: "staff", password: "456789", password_confirmation: "456789")
    user2 = User.create!(user_name: "Test2", email_address: "test2@example.com",
      role: "admin", password: "123456", password_confirmation: "123456")

    get user_management_path

    assert_includes assigns(:users), user1
    assert_includes assigns(:users), user2
  end
end
