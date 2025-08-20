class PriceHistory < ApplicationRecord
  validates :recorded_on, :price, presence: true
  belongs_to :subscription
end
