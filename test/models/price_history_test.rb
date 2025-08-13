require "test_helper"

class PriceHistoryTest < ActiveSupport::TestCase
  def setup
    @subscription = create(:subscription)
    @price_history = PriceHistory.new(subscription: @subscription, price:20, recorded_on: Date.today-3)
  end

  test "is valid with right attributes" do
    assert @price_history.valid?
  end

  test "is invalid without price" do
    @price_history.price = nil
    assert_not @price_history.valid?
  end
  
  test "is invalid without recorded_on" do
    @price_history.recorded_on = nil
    assert_not @price_history.valid?
  end
end