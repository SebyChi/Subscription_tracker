require "test_helper"

class SessionTest < ActiveSupport::TestCase
  def setup
    @user = create(:user, email_address: "test_#{SecureRandom.hex(4)}@gmail.com")
    @session = create(:session, user: @user)
  end

  test "is valid with attributes" do
    assert @session.valid?
  end

  test "is invalid without user" do
    @session.user = nil
    assert_not @session.valid?
  end
end
