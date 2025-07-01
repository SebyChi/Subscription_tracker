require "test_helper"

class SubscriptionMailerTest < ActionMailer::TestCase
  test "is_expiring" do
    mail = SubscriptionMailer.is_expiring
    assert_equal "Is expiring", mail.subject
    assert_equal [ "to@example.org" ], mail.to
    assert_equal [ "from@example.com" ], mail.from
    assert_match "Hi", mail.body.encoded
  end
end
