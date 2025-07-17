class User < ApplicationRecord
  has_secure_password
  has_many :sessions, dependent: :destroy

  has_many :subscribers, dependent: :destroy
  has_many :subscriptions, through: :subscribers

  validates :email_address, presence: true
  validates :user_name, presence: true
  validates :password, length: { minimum: 6 }, if: -> { password.present? }

  normalizes :email_address, with: ->(e) { e.strip.downcase }
end
