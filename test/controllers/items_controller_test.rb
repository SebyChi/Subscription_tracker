require "test_helper"

class ItemsControllerTest < ActionDispatch::IntegrationTest
  def setup
    @item = create(:item, value: 100)
    @user = create(:user, :usd_currency, email_address: "test_#{SecureRandom.hex(4)}@gmail.com")

    @valid_item_params = {
      item: {
        name: "Scaun",
        value: 100,
        purchased_on: Date.today,
        category: "furniture",
        serial_number: "1234"
      }
    }
    @invalid_item_params = {
      item: {
        name: "",
        cost: 20
      }
    }

    log_in_as(@user)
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
    get items_path, params: { q: { name_cont: "Masa" } }
    assert_response :success
    assert_match "Masa", response.body
  end

  test "should show item" do
    get item_path(@item)
    assert_response :success
    assert_match "Masa", response.body
  end

  test "should get new item" do
    get new_item_path
    assert_response :success
    assert_not_nil assigns(:item)
    assert_template :new
  end

  test "should create new item with valid params" do
    assert_difference("Item.count", +1) do
      post items_path, params: @valid_item_params
    end

    assert_redirected_to item_path(Item.last)

    follow_redirect!

    assert_match "Scaun", response.body
  end

  test "should not create item with invalid params" do
    Item.stubs(:calculate_base_cost).returns(true)

    assert_no_difference("Subscription.count") do
      post items_path, params: @invalid_item_params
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

    patch item_path(@item), params: @valid_item_params

    assert_redirected_to item_path(@item)

    @item.reload

    assert_equal "Scaun", @item.name
  end

  test "should not update with invalid params" do
    Item.stubs(:calculate_base_cost).returns(true)

    patch item_path(@item), params: @invalid_item_params

    assert_response :unprocessable_entity
    assert_select "form"
  end

  test "should destroy item" do
    assert_difference("Item.count", -1) do
      delete item_path(@item)
    end

    assert_redirected_to items_path

    follow_redirect!

    assert_no_match "Netflix", response.body
  end
end
