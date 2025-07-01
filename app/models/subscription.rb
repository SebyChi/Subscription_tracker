class Subscription < ApplicationRecord
    validates :name, presence: true
    validates :cost, presence: true
    validates :expires_on, presence: true
    has_paper_trail
end
