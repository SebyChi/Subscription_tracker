class Item < ApplicationRecord
    validates :name, presence: true
    validates :value, presence: true
    validates :purchased_on, presence: true
    validates :category, presence: true
    validates :serial_number, presence: true
    has_paper_trail


  def self.set_base_cost(preferred_currency, items)
      items.each do |item|
        item.base_cost = CurrencyConverter.convert(item.value, "RON", preferred_currency)
        item.save!
      end
  end

  def self.calculate_base_cost(preferred_currency, item)
      item.base_cost = CurrencyConverter.convert(item.value, "RON", preferred_currency)
      item.save!
  end

  def self.ransackable_attributes(auth_object = nil)
    [ "amount", "category", "created_at", "id", "name", "purchased_on", "serial_number", "updated_at", "value" ]
  end
   def self.ransackable_associations(auth_object = nil)
    [ "versions" ]
  end
end
