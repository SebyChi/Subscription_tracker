class Item < ApplicationRecord
  validates :name, presence: true
  validates :value, presence: true, numericality: { greater_than_or_equal_to: 0 }
  validates :purchased_on, presence: true
  validates :category, presence: true
  validates :serial_number, presence: true

  has_paper_trail

  def self.calculate_base_cost(preferred_currency, item, rates: nil)
    item.base_cost = CurrencyConverter.convert(item.value, "RON", preferred_currency, rates: rates)
  end

  def self.ransackable_attributes(auth_object = nil)
    [ "amount", "category", "created_at", "id", "name", "purchased_on", "serial_number", "updated_at", "value", "base_cost" ]
  end

  def self.ransackable_associations(auth_object = nil)
    [ "versions" ]
  end
end
