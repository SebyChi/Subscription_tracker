require "test_helper"

class UsersControllerTest < ActionDispatch::IntegrationTest
  def setup
    @user = create(:user, :usd_currency, email_address: "test_#{SecureRandom.hex(4)}@example.com")
    @user2 = create(:user, :usd_currency, user_name: "TestUser2", email_address: "test_#{SecureRandom.hex(4)}@example.com")
    @admin = create(:user, :admin, user_name: "Admin", email_address: "admin@gmail.com")

    @subscription = create(:subscription, cost: 100)
    @item = create(:item)

    @valid_user_params = {
      user: {
        user_name: "Seby",
        email_address: "seby@gmail.com",
        password: "securepassword",
        password_confirmation: "securepassword",
        preferred_currency: "USD",
        role: "admin"
      }
    }
    @invalid_user_params = {
      user: {
        email_address: "123",
        password: "securepassword",
        user_name: "Seby"
      }
    }
    @role_user_params = {
      user: {
        user_name: "Seby",
        email_address: "seby@gmail.com",
        password: "securepassword",
        password_confirmation: "securepassword",
        preferred_currency: "USD",
        role: "admin"
      }
    }

    log_in_as(@user)
  end

  test "update currency updates user currency and recalculates base cost" do
    CurrencyConverter.stub(:convert, ->(amount, from, to) { amount * 2 }) do
      patch preferences_update_path, params: {
        user: { preferred_currency: "GBP" }
      }

      @user.reload
      @item.reload

      assert_equal "GBP", @user.preferred_currency
      assert_equal 100, @item.base_cost

      assert_response :redirect
    end
  end

  test "new creates new user" do
    get new_user_path
    assert_response :success
    assert_not_nil assigns(:user)
    assert_template :new
  end

  test "should create with valid params" do
    assert_difference("User.count", 1) do
      post users_path, params: @valid_user_params
    end

    assert_redirected_to dashboard_path

    follow_redirect!

    assert_match "Logout", response.body
  end

  test "should not create new user with invalid params" do
    assert_no_difference("User.count") do
      post users_path, params: @invalid_user_params
    end

    assert_response :unprocessable_entity

    assert_select "form"
  end

  test "should take to change_user page" do
    get change_user_path(@user)
    assert_response :success
    assert_template :change_user
  end

  test "admin should update other users with valid data including role" do
    delete destroy_session_path

    log_in_as(@admin, password: "admin123")

    patch user_path(@user), params: @valid_user_params

    assert_redirected_to user_management_path

    @user.reload

    assert_equal @user.user_name, "Seby"
    assert_equal @user.role, "admin"
  end

  test "admin should not update other users with invalid data" do
    delete destroy_session_path

    log_in_as(@admin, password: "admin123")

    patch user_path(@user), params: @invalid_user_params

    assert_response :unprocessable_entity

    assert_select "form"
  end

  test "should update with valid params" do
    patch user_path(@user), params: @valid_user_params
    assert_redirected_to settings_path

    @user.reload

    assert_equal @user.user_name, "Seby"
    assert_equal @user.email_address, "seby@gmail.com"
  end

  test "should not update with invalid params" do
    patch user_path(@user), params: @invalid_user_params

    assert_response :unprocessable_entity

    assert_select "form"
  end

  test "should not update role " do
    patch user_path(@user), params: @role_user_params
    @user.reload
    assert_equal @user.role, "viewer"
  end

  test "should delete current user and redirect" do
    assert_difference("User.count", -1) do
      delete user_path(@user)
    end

    assert_redirected_to main_path
  end

  test "should delete selected user and stay on the page" do
    assert_difference("User.count", -1) do
      delete user_path(@user2)
    end

    assert_response :no_content
  end

  test "show get user to show page" do
    delete destroy_session_path
    log_in_as(@admin, password: "admin123")

    get user_path(@user)
    assert_response :success
  end

  test "show gets the versions for the user" do
    delete destroy_session_path

    log_in_as(@admin, password: "admin123")
    version1 = PaperTrail::Version.create!(
      whodunnit: @user.email_address,
      created_at: 2.days.ago,
      event: "create",
      item_id: 1,
      item_type: "Item"
      )
    version2 = PaperTrail::Version.create!(
      whodunnit: @user.email_address,
      created_at: 1.day.ago,
      event: "create",
      item_id: 2,
      item_type: "Item"
      )
    version3 = PaperTrail::Version.create!(
      whodunnit: @user2.email_address,
      created_at: 3.days.ago,
      event: "create",
      item_id: 3,
      item_type: "Item"
      )

    get user_path(@user)

    assert_response :success

    versions = assigns(:versions)

    assert_includes versions, version1
    assert_includes versions, version2
    refute_includes versions, version3
  end

  test "should update timezone and change timezone dependent values" do
    patch preferences_update_path, params: {
      user: { preferred_timezone: "Dubai" }
    }
    @user.reload
    assert_match @user.preferred_timezone, "Dubai"
  end

  test "should update language and change text to selected language" do
    patch preferences_update_path, params: {
      user: { preferred_language: "ro" }
    }
    @user.reload
    follow_redirect!
    get settings_path
    assert_match "Setări", response.body
  end
end
