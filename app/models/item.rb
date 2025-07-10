class Item < ApplicationRecord
    validates :name, presence: true
    validates :value, presence: true
    validates :purchased_on, presence: true
    validates :category, presence: true
    validates :serial_number, presence: true
    has_paper_trail

  before_save :set_base_cost

  def set_base_cost
      self.base_cost = CurrencyConverter.convert(self.value, "RON", "EUR")
  end

  def self.ransackable_attributes(auth_object = nil)
    [ "amount", "category", "created_at", "id", "name", "purchased_on", "serial_number", "updated_at", "value" ]
  end
   def self.ransackable_associations(auth_object = nil)
    [ "versions" ]
  end
end
