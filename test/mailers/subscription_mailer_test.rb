require "test_helper"

class SubscriptionMailerTest < ActionMailer::TestCase
  test "is_expiring" do
    user = users(:one)
    subscription = subscriptions(:one)

    mail = SubscriptionMailer.with(user: user, subscription: subscription).is_expiring

    assert_equal "Is expiring", mail.subject
    assert_equal [ user.email_address ], mail.to
    assert_equal [ "from@example.com" ], mail.from
    assert_match "va expira in curand", mail.body.encoded
  end
end
