require "test_helper"

class SubscriptionsControllerTest < ActionDispatch::IntegrationTest
  def setup
     @subscription = Subscription.create!(
      name: "TestSub",
      cost: 100,
      expires_on: Date.today + 30,
      plan_type: "monthly",
      category: "entertainment",
      currency: "RON"
     )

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

  test "should get index" do
    get subscriptions_path
    assert_response :success
    assert_match "Abonamente", response.body
  end

  test "should fiter by category" do
    get subscriptions_path, params: { category: "entertainment" }
    assert_response :success
    assert_match "Abonamente", response.body
  end

  test "should search by name" do
    get subscriptions_path, params: { q: { name_cont: "TestSub" } }
    assert_response :success
    assert_match "TestSub", response.body
  end

  test "should show subscription" do
    get subscription_path(@subscription)
    assert_response :success
    assert_match "TestSub", response.body
  end

  test "should get new subscription" do
    get new_subscription_path
    assert_response :success
    assert_not_nil assigns(:subscription)
    assert_template :new
  end

  test "should create a new subscription with valid params" do
    valid_params = {
      subscription: {
        name: "Netflix",
        cost: 20,
        category: "entertainment",
        expires_on: Date.today + 30,
        plan_type: "monthly",
        currency: "USD"
      }
    }

    assert_difference("Subscription.count", 1) do
      post subscriptions_path, params: valid_params
    end

    assert_redirected_to subscription_path(Subscription.last)

    follow_redirect!

    assert_match "Netflix", response.body
  end

  test "should not create subscription with invalid params" do
    Subscription.stubs(:calculate_base_cost).returns(true)

    invalid_params = {
      subscription: {
        name: "",
        cost: 20
      }
    }

    assert_no_difference("Subscription.count") do
      post subscriptions_path, params: invalid_params
    end

    assert_response :unprocessable_entity

    assert_select "form"
  end

  test "should take me to edit page" do
    get edit_subscription_path(@subscription)
    assert_response :success
    assert_not_nil assigns(:subscription)
    assert_template "edit"
  end

  test "should update with valid params" do
    Subscription.stubs(:calculate_base_cost).returns(true)

    valid_params = {
      subscription: {
        name: "Netflix update",
        cost: 20,
        category: "entertainment",
        expires_on: Date.today + 30,
        plan_type: "monthly",
        currency: "USD"
      }
    }

    patch subscription_path(@subscription), params: valid_params

    assert_redirected_to subscription_path(@subscription)

    @subscription.reload

    assert_equal "Netflix update", @subscription.name
  end

  test "should not update with invalid params" do
    Subscription.stubs(:calculate_base_cost).returns(true)

    invalid_params = {
      subscription: {
        name: "N#",
        cost: "ab"
      }
    }

    patch subscription_path(@subscription), params: invalid_params

    assert_response :unprocessable_entity
    assert_select "form"
  end

  test "should destroy subscription" do
    assert_difference("Subscription.count", -1) do
      delete subscription_path(@subscription)
    end

    assert_redirected_to subscriptions_path

    follow_redirect!

    assert_no_match "TestSub", response.body
  end
end
