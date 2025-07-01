class Item < ApplicationRecord
    validates :name, presence: true
    validates :value, presence: true
    validates :amount, presemce: true
end
