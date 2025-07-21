require "test_helper"

class ItemsControllerTest < ActionDispatch::IntegrationTest
  def setup
    @item = Item.create!(
      name: "TestItem",
      value: 100,
      category: "furniture",
      serial_number: "1234",
      purchased_on: Date.today
    )

    @user = User.create!(
      email_address: "test_#{SecureRandom.hex(4)}@example.com",
      user_name: "TestUser",
      password: "securepassword",
      password_confirmation: "securepassword",
      preferred_currency: "USD"
    )

    post session_path, params: {
      email_address: @user.email_address,
      password: "securepassword"
    }
  end

  test "should get index" do
    get items_path
    assert_response :success
    assert_match "Bunuri", response.body
  end

  test "should fiter by category" do
    get items_path, params: { category: "furniture" }
    assert_response :success
    assert_match "Bunuri", response.body
  end

  test "should search by name" do
    get items_path, params: { q: { name_cont: "TestItem" } }
    assert_response :success
    assert_match "TestItem", response.body
  end

  test "should show item" do
    get item_path(@item)
    assert_response :success
    assert_match "TestItem", response.body
  end

  test "should get new item" do
    get new_item_path
    assert_response :success
    assert_not_nil assigns(:item)
    assert_template :new
  end

  test "should create new item with valid params" do
    valid_params = {
      item: {
        name: "Masa",
        value: 100,
        purchased_on: Date.today,
        category: "furniture",
        serial_number: "1234"
      }
    }

    assert_difference("Item.count", +1) do
      post items_path, params: valid_params
    end

    assert_redirected_to item_path(Item.last)

    follow_redirect!

    assert_match "Masa", response.body
  end

  test "should not create item with invalid params" do
    Item.stubs(:calculate_base_cost).returns(true)

    invalid_params = {
      item: {
        name: "",
        cost: 20
      }
    }

    assert_no_difference("Subscription.count") do
      post items_path, params: invalid_params
    end

    assert_response :unprocessable_entity

    assert_select "form"
  end

  test "should take me to edit page" do
    get edit_item_path(@item)
    assert_response :success
    assert_not_nil assigns(:item)
    assert_template "edit"
  end

  test "should update with valid params" do
    Item.stubs(:calculate_base_cost).returns(true)

    valid_params = {
      item: {
        name: "Masa ikea",
        value: 100,
        category: "furniture",
        purchased_on: Date.today,
        serial_number: "1234"
      }
    }

    patch item_path(@item), params: valid_params

    assert_redirected_to item_path(@item)

    @item.reload

    assert_equal "Masa ikea", @item.name
  end

  test "should not update with invalid params" do
    Item.stubs(:calculate_base_cost).returns(true)

    invalid_params = {
      item: {
        name: "Ab$",
        value: "ab"
      }
    }

    patch item_path(@item), params: invalid_params

    assert_response :unprocessable_entity
    assert_select "form"
  end

  test "should destroy item" do
    assert_difference("Item.count", -1) do
      delete item_path(@item)
    end

    assert_redirected_to items_path

    follow_redirect!

    assert_no_match "TestItem", response.body
  end
end
