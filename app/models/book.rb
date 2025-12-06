class Book < ApplicationRecord
  has_many :borrowings, dependent: :destroy

  validates :title, :author, :genre, :isbn, presence: true
  validates :total_copies, numericality: { greater_than_or_equal_to: 0 }
  validates :available_copies, numericality: { greater_than_or_equal_to: 0 }
  validates :isbn, uniqueness: true

  before_validation :set_default_available_copies, on: :create

  scope :search, lambda { |query|
    return all if query.blank?

    q = "%#{query.downcase}%"
    where(
      'LOWER(title) LIKE ? OR LOWER(author) LIKE ? OR LOWER(genre) LIKE ?',
      q, q, q
    )
  }

  private

  def set_default_available_copies
    self.available_copies ||= total_copies
  end
end
