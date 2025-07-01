class Subscription < ApplicationRecord
    validates :name, presence: true
    validates :cost, presence: true
    validates :expires_on, presence: true
    has_many :subscribers, dependent: :destroy
    has_paper_trail

    after_update_commit :notify_subscribers, if: :subscription_expiring

    def subscription_expiring
        if expires_on <= Date.today + 5
            true
        end
    end

    def notify_subscribers
        subscribers.each do |subscriber|
        SubscriptionMailer.with(subscription: self, subscriber:
         subscriber).is_expiring.deliver_later
        end
    end
end
