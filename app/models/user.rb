class User < ApplicationRecord
  devise :database_authenticatable

  validates :username, uniqueness: { case_sensitive: false }
end
