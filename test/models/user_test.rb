require "test_helper"

class UserTest < ActiveSupport::TestCase
  def setup
    @user = User.new(
      email_address: "test@example.com",
      user_name: "TestUser",
      password: "securepassword",
      password_confirmation: "securepassword",
      preferred_currency: "RON",
      role: "admin"
      )
    @user2 = User.new(
      email_address: "test_#{SecureRandom.hex(4)}@example.com",
      user_name: "TestUser2",
      password: "securepassword2",
      password_confirmation: "securepassword2",
      preferred_currency: "USD",
      role: "staff"
    )
    @user3 = User.new(
      user_name: "TestUser3",
      email_address: "test_#{SecureRandom.hex(4)}@example.com",
      password: "p@ssw0rd",
      password_confirmation: "p@ssw0rd"
    )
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
    @user.email_address = "unique_#{SecureRandom.hex(4)}@example.com"
    @user.save!

    subscription = Subscription.create!(
      name: "Netflix",
      cost: 30,
      expires_on: Date.today + 30,
      plan_type: "monthly",
      category: "entertainment",
      currency: "EUR"
    )

    @user.subscriptions << subscription
    assert_includes @user.subscriptions, subscription
  end

  test "has many sessions" do
    @user.email_address = "unique_#{SecureRandom.hex(4)}@example.com"
    @user.save!

    session = Session.create!(
      user: @user,
      ip_address: "127.0.0.1",
      user_agent: "RSpec/1.0"
    )

    assert_includes @user.sessions, session
  end

  test "validates admin" do
    assert @user.admin?
  end

  test "doesnt validate admin" do
    @user.role = "staff"
    assert_not @user.admin?
  end

  test "currency is set to RON after creation" do
    assert_equal @user3.preferred_currency, "RON"
  end

  test "currency doesnt get overwritten by creation" do
    @user3.preferred_currency = "USD"
    assert_equal @user3.preferred_currency, "USD"
  end

  test "role is set to staff after creation" do
    assert_equal @user3.role, "staff"
  end

  test "role doesnt get overwritten when creating" do
    @user3.role = "admin"
    assert_equal @user3.role, "admin"
  end
end
