require 'rails_helper'

RSpec.describe 'Borrowings API', type: :request do
  let!(:member) do
    User.create!(
      name: 'Mia',
      email: 'mia@example.com',
      password: 'password',
      role: :member
    )
  end

  let!(:librarian) do
    User.create!(
      name: 'Libby',
      email: 'libby@example.com',
      password: 'password',
      role: :librarian
    )
  end

  let!(:book) do
    Book.create!(
      title: 'Dune',
      author: 'Frank Herbert',
      genre: 'Sci-Fi',
      isbn: '111',
      total_copies: 1
    )
  end

  let(:member_headers) do
    member.regenerate_auth_token!
    { 'Authorization' => member.auth_token }
  end

  let(:librarian_headers) do
    librarian.regenerate_auth_token!
    { 'Authorization' => librarian.auth_token }
  end

  it 'allows a member to borrow an available book' do
    post '/api/v1/borrowings', params: { book_id: book.id }, headers: member_headers

    expect(response).to have_http_status(:created)
    json = JSON.parse(response.body)
    expect(json['book']['title']).to eq('Dune')
  end

  it 'forbids a librarian from borrowing' do
    post '/api/v1/borrowings', params: { book_id: book.id }, headers: librarian_headers

    expect(response).to have_http_status(:forbidden)
  end

  it 'allows librarian to mark a book as returned' do
    borrowing = Borrowing.create!(
      user: member,
      book: book,
      borrowed_at: Time.current,
      due_at: 2.weeks.from_now
    )

    patch "/api/v1/borrowings/#{borrowing.id}", headers: librarian_headers

    expect(response).to have_http_status(:ok)
    expect(borrowing.reload.returned_at).to be_present
    expect(book.reload.available_copies).to eq(1)
  end
end
