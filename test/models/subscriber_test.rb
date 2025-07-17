require "test_helper"

class SubscriberTest < ActiveSupport::TestCase
  def setup
    @user = User.create!(
      email_address: "user@example.com",
      user_name: "UserTest",
      password: "securepassword",
      password_confirmation: "securepassword"
    )
    @subscription = Subscription.create!(
      name: "Netflix",
      cost: 15,
      expires_on: Date.today + 30,
      plan_type: "monthly",
      category: "entertainment",
      currency: "USD"
    )
    @subscriber = Subscriber.new(user: @user, subscription: @subscription)
  end

  test "is valid with user and subscription" do
    assert @subscriber.valid?
  end

  test "is invalid without user" do
    @subscriber.user = nil
    assert_not @subscriber.valid?
  end

  test "is invalid without subscription" do
    @subscriber.subscription = nil
    assert_not @subscriber.valid?
  end
end
