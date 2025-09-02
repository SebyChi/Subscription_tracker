require "test_helper"

class DashboardControllerTest < ActionDispatch::IntegrationTest
  def setup
    @item = create(:item)
    @subscription = create(:subscription)
    @user = create(:user, :usd_currency, user_name: "Seby", email_address: "test_#{SecureRandom.hex(4)}@example.com", role: "admin")
    log_in_as(@user)
  end

  test "should get dashboard page show" do
    get dashboard_path
    assert_response :success
    assert_template :show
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
    user1 = create(:user, user_name: "Test1", email_address: "test1@example.com",
      role: "staff", password: "456789", password_confirmation: "456789")
    user2 = create(:user, user_name: "Test2", email_address: "test2@example.com",
      role: "admin", password: "123456", password_confirmation: "123456")

    get user_management_path

    assert_includes assigns(:users), user1
    assert_includes assigns(:users), user2
  end
end
