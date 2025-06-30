class Subscription < ApplicationRecord
    validates :name, presence: true
    validates :cost, presence: true
end
