class User < ApplicationRecord
  devise :database_authenticatable, :recoverable, :rememberable, :validatable

  has_one :profile, dependent: :destroy
  accepts_nested_attributes_for :profile, update_only: true

  scope :by_email, ->(email) { where("LOWER(email) LIKE ?", "%#{email.downcase}%") if email.present? }
  scope :by_name, ->(name) { joins(:profile).where("LOWER(profiles.name) LIKE ?", "%#{name.downcase}%") if name.present? }
  scope :by_role, ->(role) { joins(:profile).where(profiles: { role: }) if role.present? }

  def admin?
    profile&.admin? || false
  end
end
