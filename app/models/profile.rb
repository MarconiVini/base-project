class Profile < ApplicationRecord
  belongs_to :user

  enum :role, {
    user: 1,
    admin: 255
  }
end
