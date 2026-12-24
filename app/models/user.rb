class User < ApplicationRecord
  devise :database_authenticatable,
         :validatable, :trackable, :timeoutable

  validates :username, presence: true, uniqueness: { case_sensitive: false }

  def admin?
    superadmin?
  end

  protected

  def email_required?
    false
  end

  def will_save_change_to_email?
    false
  end
end
