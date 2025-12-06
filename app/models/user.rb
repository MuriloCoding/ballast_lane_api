class User < ApplicationRecord
  has_secure_password

  enum :role, { member: 0, librarian: 1 }

  has_many :borrowings, dependent: :destroy

  validates :name, presence: true
  validates :email, presence: true, uniqueness: true
  validates :role, presence: true

  before_create :set_auth_token

  def regenerate_auth_token!
    update!(auth_token: generate_unique_token)
  end

  private

  def set_auth_token
    self.auth_token = generate_unique_token
  end

  def generate_unique_token
    loop do
      token = SecureRandom.hex(20)
      break token unless self.class.exists?(auth_token: token)
    end
  end
end
