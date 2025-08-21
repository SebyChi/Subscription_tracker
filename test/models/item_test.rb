require "test_helper"

class ItemTest < ActiveSupport::TestCase
    def setup
      @item = create(:item)
    end

    test "is valid will all attributes" do
        assert @item.valid?
    end

    test "is invalid without name" do
        @item.name = nil
        assert_not @item.valid?
    end

    test "is invalid without value" do
        @item.value = nil
        assert_not @item.valid?
    end

    test "is invalid without purchased_on" do
        @item.purchased_on = nil
        assert_not @item.valid?
    end

    test "is invalid without category" do
        @item.category = nil
        assert_not @item.valid?
    end

    test "is invalid without serial_number" do
        @item.serial_number = nil
        assert_not @item.valid?
        assert_includes @item.errors[:serial_number], "can't be blank"
    end

    test "calculate_base_cost converts value to preferred currency" do
      preferred_currency = "EUR"
      @item.value = 190
      Item.calculate_base_cost(preferred_currency, @item)
      assert_in_delta 38, @item.base_cost, 1
    end

    test "ransackable attributes" do
        expected_attributes = [
            "amount", "category", "created_at", "id", "name",
            "purchased_on", "serial_number", "updated_at", "value",
            "base_cost"
    ]
        assert_equal expected_attributes, Item.ransackable_attributes
    end

    test "ransackable associations" do
        expected_associations = [ "versions" ]
        assert_equal expected_associations, Item.ransackable_associations
    end
end
