require "test_helper"

class UsersControllerTest < ActionDispatch::IntegrationTest
  def setup
    @user = User.create!(
      user_name: "TestUser",
      email_address: "test_#{SecureRandom.hex(4)}@example.com",
      password: "securepassword",
      password_confirmation: "securepassword",
      preferred_currency: "USD"
    )

    @subscription = subscriptions(:one)
    @item = items(:one)

    post session_path, params: {
      email_address: @user.email_address,
      password: "securepassword"
    }
  end

  test "update currency updates user currency and recalculates base cost" do
    CurrencyConverter.stub(:convert, ->(amount, from, to) { amount * 2 }) do
      patch preferred_currency_path, params: {
        user: { preferred_currency: "GBP" }
      }

      @user.reload
      @subscription.reload
      @item.reload

      assert_equal "GBP", @user.preferred_currency
      assert_equal 200, @subscription.base_cost
      assert_equal 100, @item.base_cost

      assert_response :redirect
    end
  end

  test "new creates new user" do
    get new_user_path
    assert_response :success
    assert_not_nil assigns(:user)
    assert_template :new
  end

  test "should create with valid params" do
    valid_params = {
      user: {
        user_name: "Seby",
        email_address: "test_#{SecureRandom.hex(4)}@example.com",
        password: "securepassword",
        password_confirmation: "securepassword",
        preferred_currency: "USD"
     }
    }

    assert_difference("User.count", 1) do
      post users_path, params: valid_params
    end

    assert_redirected_to dashboard_path

    follow_redirect!

    assert_match "Logout", response.body
  end

  test "should not create new user with invalid params" do
    invalid_params = {
      user: {
        email_address: "123",
        password: "securepassword",
        user_name: "Seby"
      }
    }
    assert_no_difference("User.count") do
      post users_path, params: invalid_params
    end

    assert_response :unprocessable_entity

    assert_select "form"
  end

  test "should take to edit page" do
    get edit_user_path(@user)
    assert_response :success
    assert_template :edit
  end

  test "should update with valid params" do
    valid_params = {
      user: {
        user_name: "Seby",
        email_address: "seby@gmail.com",
        password: "securepassword",
        password_confirmation: "securepassword",
        preferred_currency: "USD"
      }
    }

    patch user_path(@user), params: valid_params

    assert_redirected_to settings_path

    @user.reload

    assert_equal @user.user_name, "Seby"
    assert_equal @user.email_address, "seby@gmail.com"
  end

  test "should not update with invalid params" do
    invalid_params = {
      user: {
        user_name: "Seby",
        email_address: "123",
        password: "securepassword",
        password_confirmation: "securepassword",
        preferred_currency: "USD"
      }
    }

    patch user_path(@user), params: invalid_params

    assert_response :unprocessable_entity

    assert_select "form"
  end

  test "should delete current user and redirect" do
    assert_difference("User.count", -1) do
      delete user_path(@user)
    end

    assert_redirected_to main_path
  end

  test "should delete selected user and stay on the page" do
    @user2 = User.create!(
      user_name: "TestUser2",
      email_address: "test_#{SecureRandom.hex(4)}@example.com",
      password: "securepassword123",
      password_confirmation: "securepassword123",
      preferred_currency: "USD"
    )
    assert_difference("User.count", -1) do
      delete user_path(@user2)
    end

    assert_response :no_content
  end
end
