require "test_helper"

class UserTest < ActiveSupport::TestCase
  def setup
    @user = build(:user, role: "admin", email_address: "test@example.com")
    @user2 = build(:user, :usd_currency, user_name: "TestUser2")
    @user3 = build(:user, user_name: "TestUser3")
  end

  test "is valid with attributes" do
      assert @user.valid?
  end

  test "is invalid without email_address" do
    @user.email_address = nil
    assert_not @user.valid?
  end

  test "is invalid without user_name" do
    @user.user_name = nil
    assert_not @user.valid?
  end

  test "email address is normalized" do
    assert_equal "test@example.com", @user.email_address
  end

  test "password must be present" do
    @user.password = @user.password_confirmation = ""
    assert_not @user.valid?
  end

  test "password and confirmation must match" do
    @user.password_confirmation = "wrong"
    assert_not @user.valid?
  end

  test "password must have minimum length" do
    @user.password = @user.password_confirmation = "123"
    assert_not @user.valid?
  end

  test "has many subscriptions through subscribers" do
    user = create(:user, email_address: "unique_#{SecureRandom.hex(4)}@example.com")
    subscription = create(:subscription)

    user.subscriptions << subscription
    assert_includes user.subscriptions, subscription
  end

  test "has many sessions" do
    user = create(:user)
    session = create(:session, user: user)

    assert_includes user.sessions, session
  end

  test "validates admin" do
    assert @user.admin?
  end

  test "validates contributor" do
    @user.role = "contributor"
    assert @user.contributor?
  end

  test "doesnt validate admin" do
    @user.role = "viewer"
    assert_not @user.admin?
  end

  test "currency is set to RON after creation" do
    assert_equal @user3.preferred_currency, "RON"
  end

  test "currency doesnt get overwritten by creation" do
    @user3.preferred_currency = "USD"
    assert_equal @user3.preferred_currency, "USD"
  end

  test "role is set to viewer after creation" do
    assert_equal @user3.role, "viewer"
  end

  test "role doesnt get overwritten when creating" do
    @user3.role = "admin"
    assert_equal @user3.role, "admin"
  end

  test "preferred timezone gets set to Bucharest EET when creating" do
    assert_equal @user3.preferred_timezone, "Bucharest"
  end
end
