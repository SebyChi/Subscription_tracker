class PriceHistory < ApplicationRecord
  validates :recorded_on, :price, presence: true
  belongs_to :subscription

  has_paper_trail
end
