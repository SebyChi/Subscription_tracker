require "test_helper"

class SubscriberTest < ActiveSupport::TestCase
  def setup
    @user = create(:user)
    @subscription = create(:subscription)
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
