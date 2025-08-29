require "test_helper"

class SubscribersControllerTest < ActionDispatch::IntegrationTest
  def setup
    @user = create(:user)
    @sub1 = create(:subscription, cost: 15, currency: "USD")
    @sub2 = create(:subscription, cost: 10, name: "HBO", currency: "USD")
    Subscription.where.not(id: [ @sub1.id, @sub2.id ]).delete_all

    log_in_as(@user)
  end

  test "should create new subscriber when subscriber doesnt exist and redirect" do
    assert_difference("Subscriber.count", 1) do
      post toggle_subscription_subscribers_path(@sub1)
    end

    assert_redirected_to subscription_path(@sub1)
  end

  test "should delete suscriber when it exists and redirect" do
    post toggle_subscription_subscribers_path(@sub1)
    assert_difference("Subscriber.count", -1) do
      post toggle_subscription_subscribers_path(@sub1)
    end

    assert_redirected_to subscription_path(@sub1)
  end

  test "should subscribe user to all subscriptions and redirect" do
    assert_difference("Subscriber.count", 2) do
      post subscriber_all_subscribers_path
    end

    assert_redirected_to settings_path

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
