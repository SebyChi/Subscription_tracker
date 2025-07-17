require "test_helper"

class SessionTest < ActiveSupport::TestCase
  def setup
    @user = User.create!(
      email_address: "test_#{SecureRandom.hex(4)}@example.com",
      user_name: "TestUser",
      password: "securepassword",
      password_confirmation: "securepassword"
    )

    @session = Session.new(
      user: @user,
      ip_address: "127.0.0.1",
      user_agent: "TestAgent"
    )
  end

  test "is valid with attributes" do
    assert @session.valid?
  end

  test "is invalid without user" do
    @session.user = nil
    assert_not @session.valid?
  end
end
