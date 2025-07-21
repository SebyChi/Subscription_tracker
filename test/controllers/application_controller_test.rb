require "test_helper"
require "ostruct"

class ApplicationControllerTest < ActionDispatch::IntegrationTest
  def setup
    @user = User.create!(
      email_address: "test_#{SecureRandom.hex(4)}@example.com",
      user_name: "TestUser",
      password: "securepassword",
      password_confirmation: "securepassword",
      preferred_currency: "USD"
    )
    post session_path, params: {
      email_address: @user.email_address,
      password: "securepassword"
    }
  end

  test "redirects to dashboard if logged in" do
    Current.stub(:session, OpenStruct.new(user: @user)) do
      get welcome_path
      assert_redirected_to dashboard_path
    end
  end

  test "redirects to main if not logged in" do
    Current.stub(:session, OpenStruct.new(user: nil)) do
      get welcome_path
      assert_redirected_to main_path
    end
  end

  test "should get main" do
    get main_path
    assert_response :success
    assert_match "Inventory", response.body
  end
end
