require "test_helper"

class PasswordsControllerTest < ActionDispatch::IntegrationTest
  def setup
    @user = User.create!(
      user_name: "Seby",
      email_address: "test_#{SecureRandom.hex(4)}@example.com",
      password: "securepassword",
      password_confirmation: "securepassword",
      preferred_currency: "USD"
    )
  end

  test "should take user to new page" do
    get new_password_path

    assert_response :success

    assert_match "Forgot your password?", response.body
  end

  test "create sends password reset email to user if user exists" do
    assert_enqueued_emails 1 do
      post passwords_path, params: { email_address: @user.email_address }
    end

    assert_redirected_to new_session_path

    assert_equal "Password reset instructions sent (if user with that email address exists).", flash[:notice]
  end

  test "create doesnt send password reset email if user doesnt exist" do
    assert_no_enqueued_emails do
      post passwords_path, params: { email_address: "nonexistent@example.com" }
    end

    assert_redirected_to new_session_path

    assert_equal "Password reset instructions sent (if user with that email address exists).", flash[:notice]
  end

  test "should get edit password reset form with valid token" do
    token = @user.signed_id(purpose: "password_reset", expires_in: 1.hour)

    get edit_password_path(token: token)
    assert_response :success
  end

  test "should update password with valid params and redirect" do
    token = @user.signed_id(purpose: "password_reset", expires_in: 1.hour)

    valid_params = {
      password: "newpassword",
      password_confirmation: "newpassword"
    }

    patch password_path(token), params: valid_params

    assert_response :redirect
    follow_redirect!
    assert_match "Password has been reset", response.body

    @user.reload
    assert @user.authenticate("newpassword")
  end
end
