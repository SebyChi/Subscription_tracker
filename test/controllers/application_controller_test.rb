require "test_helper"
require "ostruct"

class ApplicationControllerTest < ActionDispatch::IntegrationTest
  def setup
    @user = create(:user, :usd_currency, email_address: "test_#{SecureRandom.hex(4)}@example.com")
    log_in_as(@user)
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
    Current.stub(:session, OpenStruct.new(user: nil)) do
      get main_path
      assert_response :success
      assert_match "Inventory", response.body
    end
  end
end
