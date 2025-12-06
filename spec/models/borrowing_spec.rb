require 'rails_helper'

RSpec.describe Borrowing, type: :model do
  let(:user) { User.create!(name: 'Mia', email: 'mia@example.com', password: 'password', role: :member) }
  let(:book) { Book.create!(title: 'Dune', author: 'Frank Herbert', genre: 'Sci-Fi', isbn: '111', total_copies: 1) }

  it 'creates a borrowing when book is available' do
    borrowing = Borrowing.create(
      user: user,
      book: book,
      borrowed_at: Time.current,
      due_at: 2.weeks.from_now
    )

    expect(borrowing).to be_valid
    expect(book.reload.available_copies).to eq(0)
  end

  it 'does not allow borrowing when no copies are available' do
    Borrowing.create!(
      user: user,
      book: book,
      borrowed_at: Time.current,
      due_at: 2.weeks.from_now
    )

    borrowing2 = Borrowing.new(
      user: user,
      book: book,
      borrowed_at: Time.current,
      due_at: 2.weeks.from_now
    )

    expect(borrowing2).not_to be_valid
    expect(borrowing2.errors.full_messages.join).to match(/no available copies/)
  end

  it 'does not allow the same user to borrow the same book twice' do
    Borrowing.create!(
      user: user,
      book: book,
      borrowed_at: Time.current,
      due_at: 2.weeks.from_now
    )

    borrowing2 = Borrowing.new(
      user: user,
      book: book,
      borrowed_at: Time.current,
      due_at: 2.weeks.from_now
    )

    expect(borrowing2).not_to be_valid
    expect(borrowing2.errors.full_messages.join).to match(/already borrowed/)
  end
end
