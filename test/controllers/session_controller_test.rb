require "test_helper"

class SessionControllerTest < ActionDispatch::IntegrationTest
  def setup
    @user = User.create!(
      email_address: "test_#{SecureRandom.hex(4)}@example.com",
      user_name: "TestUser",
      password: "securepassword",
      password_confirmation: "securepassword"
    )
  end

  test "should get new session page" do
    get new_session_path
    assert_response :success
  end

  test "should create new session with valid credentials" do
    post session_path, params: {
      email_address: @user.email_address,
      password: "securepassword"
    }
    assert_response :redirect
    assert_equal @user.id, session[:user_id]
  end

test "should delete session" do
  post session_path, params: {
    email_address: @user.email_address,
    password: "securepassword"
  }

  assert_response :redirect

  delete destroy_session_path
  assert_redirected_to main_path

  follow_redirect!
  assert_response :success

  assert_no_match @user.user_name, response.body
end

test "redirects when authenticated" do
  post session_path, params: {
    email_address: @user.email_address,
    password: "securepassword"
  }
  get new_session_path

  assert_redirected_to root_path

  assert_equal I18n.t("auth.session.already_signed_in"), flash[:alert]
end
end
