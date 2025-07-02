class Subscription < ApplicationRecord
    validates :name, presence: true
    validates :cost, presence: true
    validates :expires_on, presence: true


    has_many :subscribers, dependent: :destroy
    has_many :users, through: :subscribers

    has_paper_trail


    def self.subscription_expiring
         where("expires_on <= ?", Date.today + 5).find_each do |subscription|
            subscription.notify_users
         end
    end

    def notify_users
        users.find_each do |user|
        SubscriptionMailer.with(subscription: self, user: user).is_expiring.deliver_later
        end
    end
end
