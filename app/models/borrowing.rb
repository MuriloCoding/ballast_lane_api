class Borrowing < ApplicationRecord
  belongs_to :user
  belongs_to :book

  validates :borrowed_at, :due_at, presence: true

  scope :active, -> { where(returned_at: nil) }
  scope :overdue, -> { active.where('due_at < ?', Time.current) }

  validate :book_must_have_available_copies, on: :create
  validate :user_cannot_borrow_same_book_twice, on: :create

  after_create :decrement_book_available_copies
  after_update :increment_book_available_copies_if_returned

  private

  def book_must_have_available_copies
    if book.available_copies.to_i <= 0
      errors.add(:book, 'has no available copies')
    end
  end

  def user_cannot_borrow_same_book_twice
    if Borrowing.active.exists?(user_id: user_id, book_id: book_id)
      errors.add(:base, 'User has already borrowed this book')
    end
  end

  def decrement_book_available_copies
    book.decrement!(:available_copies)
  end

  def increment_book_available_copies_if_returned
    if saved_change_to_returned_at? && returned_at.present?
      book.increment!(:available_copies)
    end
  end
end
