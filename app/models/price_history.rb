class PriceHistory < ApplicationRecord
  validates :recorded_on, :price, presence: true
  validates :user_observation, allow_blank: true, length: { maximum: 500 }

  belongs_to :subscription

  has_paper_trail
end
