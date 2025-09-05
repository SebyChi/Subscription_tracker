require "test_helper"

class SubscriptionsControllerTest < ActionDispatch::IntegrationTest
  def setup
    @subscription = create(:subscription, cost: 100, currency: "USD")
    @user = create(:user, :usd_currency, email_address: "test_#{SecureRandom.hex(4)}@example.com")

    @valid_subscription_params = {
      subscription: {
        name: "Netflix update",
        cost: 20,
        category: "entertainment",
        expires_on: Date.today + 30,
        plan_type: "monthly",
        currency: "USD",
        typology: "Fixed",
        status: "true",
        user_observation: "aaaaaaaaaaaaaa"
      }
    }
    @invalid_subscription_params = {
      subscription: {
        name: "",
        cost: 20
      }
    }

    Subscription.reset_callbacks(:commit)

    log_in_as(@user)
  end

  test "should get index" do
    get subscriptions_path
    assert_response :success
    assert_match "Subscriptions", response.body
  end

  test "should filter by category" do
    get subscriptions_path, params: { category: "entertainment" }
    assert_response :success
    assert_match "Subscriptions", response.body
  end

  test "should search by name" do
    get subscriptions_path, params: { q: { name_cont: "Netflix" } }
    assert_response :success
    assert_match "Netflix", response.body
  end

  test "should show subscription" do
    get subscription_path(@subscription)
    assert_response :success
    assert_match "Netflix", response.body
  end

  test "should get new subscription" do
    get new_subscription_path
    assert_response :success
    assert_not_nil assigns(:subscription)
    assert_template :new
  end

  test "should create a new subscription with valid params" do
    assert_difference("Subscription.count", 1) do
      post subscriptions_path, params: @valid_subscription_params
    end

    assert_redirected_to subscription_path(Subscription.last)

    follow_redirect!

    assert_match "Netflix", response.body
  end

  test "should not create subscription with invalid params" do
    Subscription.stubs(:calculate_base_cost).returns(true)

    assert_no_difference("Subscription.count") do
      post subscriptions_path, params: @invalid_subscription_params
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
    Subscription.stubs(:convert_monthly).returns(true)

    patch subscription_path(@subscription), params: @valid_subscription_params

    assert_redirected_to subscription_path(@subscription)

    @subscription.reload

    assert_equal "Netflix update", @subscription.name
  end

  test "should not update with invalid params" do
    Subscription.stubs(:convert_monthly).returns(true)

    patch subscription_path(@subscription), params: @invalid_subscription_params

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

  test "advanced edit takes user to the correct page" do
    get advanced_edit_subscription_path(@subscription)
    assert_response :success
  end

  test "suspend suspends subscription if it is active" do
    patch suspend_subscription_path(@subscription)
    @subscription.reload
    assert_not @subscription.status
  end

  test "suspend activates the subscription if it is inactive" do
    @sub = create(:subscription, status: false)
    patch suspend_subscription_path(@sub)
    @sub.reload
    assert_equal true, @sub.status
  end

  test "suspends calls on_status_active when status gets active" do
    Subscription.any_instance.expects(:on_status_active).once
    @subscription.update_column(:status, false)
    patch suspend_subscription_path(@subscription)
  end

  test "suspends doesnt call on_status_active when status is false" do
    Subscription.any_instance.expects(:on_status_active).never
    patch suspend_subscription_path(@subscription)
  end
end
