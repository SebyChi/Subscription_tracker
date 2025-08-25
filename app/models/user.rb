class User < ApplicationRecord
  has_secure_password
  has_many :sessions, dependent: :destroy

  has_many :subscribers, dependent: :destroy
  has_many :subscriptions, through: :subscribers

  validates :email_address, presence: true,
    format: { with: /\A[^@\s]+@[^@\s]+\z/, message: "must be a valid email" }
  validates :user_name, presence: true
  validates :password, length: { minimum: 6 }, if: -> { password.present? }

  normalizes :email_address, with: ->(e) { e.strip.downcase }

  def admin?
    role.humanize== "Admin"
  end

  def contributor?
    role.humanize=="Contributor"
  end

  def has_permissions?
    self.contributor? || self.admin?
  end

  after_initialize do
    self.preferred_currency ||= "RON"
  end

  after_initialize do
    self.role ||= "viewer"
  end

  after_initialize do
    self.preferred_timezone ||= "Bucharest"
  end
end
