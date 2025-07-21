require "test_helper"

class SubscribersControllerTest < ActionDispatch::IntegrationTest
  def setup
    @user = User.create!(
      email_address: "user@example.com",
      user_name: "UserTest",
      password: "securepassword",
      password_confirmation: "securepassword"
    )

    @sub1 = Subscription.create!(
      name: "Netflix",
      cost: 15,
      expires_on: Date.today + 30,
      plan_type: "monthly",
      category: "entertainment",
      currency: "USD"
    )

    @sub2 = Subscription.create!(
      name: "HBO",
      cost: 10,
      expires_on: Date.today + 30,
      plan_type: "monthly",
      category: "entertainment",
      currency: "USD"
    )
    Subscription.where.not(id: [ @sub1.id, @sub2.id ]).delete_all

    post session_path, params: {
      email_address: @user.email_address,
      password: "securepassword"
    }
  end

  test "should create subscriber and redirect user when exists" do
    assert_difference("Subscriber.count", 1) do
      post subscription_subscribers_path(@sub1), params: {
        subscriber: { email_address: @user.email_address }
      }
    end

    assert_redirected_to subscription_path(@sub1)
    assert_equal "Reusit", flash[:notice]
  end

  test "should redirect to root when user doesn't exist" do
    assert_no_difference("Subscriber.count") do
      post subscription_subscribers_path(@sub1), params: {
        subscriber: { email_address: "nonexistent@example.com" }
      }
    end

    assert_redirected_to root_path
    assert_equal "Failed", flash[:alert]
  end

  test "should not create duplicate if subscriber for same user exists" do
    @sub1.subscribers.create!(user: @user)

    assert_no_difference("Subscriber.count") do
      post subscription_subscribers_path(@sub1), params: {
        subscriber: { email_address: @user.email_address }
      }
    end

    assert_redirected_to subscription_path(@sub1)
    assert_equal "Reusit", flash[:notice]
  end

  test "should subscribe user to all subscriptions and redirect" do
    assert_difference("Subscriber.count", 2) do
      post subscriber_all_subscribers_path
    end

    assert_redirected_to settings_path
    assert_equal "Te-ai abonat", flash[:notice]

    assert @sub1.subscribers.exists?(user_id: @user.id)
    assert @sub2.subscribers.exists?(user_id: @user.id)
  end

  test "should redirect to login path if user is not logged in" do
    delete destroy_session_path

    assert_no_difference("Subscriber.count") do
      post subscriber_all_subscribers_path
    end

    assert_redirected_to new_session_path
  end

  test "should unsubscribe user from all and redirect" do
    @sub1.subscribers.create!(user: @user)
    @sub2.subscribers.create!(user: @user)

    assert_difference("Subscriber.count", -2) do
      post unsubscribe_all_subscribers_path
    end

    assert_redirected_to settings_path

    assert_equal "Te-ai dezabonat", flash[:notice]

    assert_not @sub1.subscribers.exists?(user_id: @user.id)
    assert_not @sub2.subscribers.exists?(user_id: @user.id)
  end

  test "should redirect to root when not logged in and unsubscribe all" do
    delete destroy_session_path

    assert_no_difference("Subscriber.count") do
      post unsubscribe_all_subscribers_path
    end

    assert_redirected_to new_session_path
  end

  test "should unsubscribe from subscription and redirect user" do
    subscriber = @sub1.subscribers.create!(user: @user)

    assert_difference("Subscriber.count", -1) do
      delete subscription_subscriber_path(@sub1, subscriber)
    end

    assert_redirected_to subscription_path(@sub1)

    assert_not @sub1.subscribers.exists?(user_id: @user.id)
  end

  test "should redirect to login when not logged in" do
    subscriber = @sub1.subscribers.create!(user: @user)

    delete destroy_session_path

    assert_no_difference("Subscriber.count") do
      delete subscription_subscriber_path(@sub1, subscriber)
    end

    assert_redirected_to new_session_path
  end
end
