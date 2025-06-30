class Subscription < ApplicationRecord
    validates :name, presence: true
    validates :cost, presence: true
    validates :expires_on, presence: true
end
