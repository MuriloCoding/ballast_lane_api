require 'rails_helper'

RSpec.describe 'Dashboards API', type: :request do
  let!(:librarian) do
    User.create!(
      name: 'Libby',
      email: 'libby-dashboard@example.com',
      password: 'password',
      role: :librarian
    )
  end

  let!(:member) do
    User.create!(
      name: 'Mia',
      email: 'mia-dashboard@example.com',
      password: 'password',
      role: :member
    )
  end

  let!(:book1) do
    Book.create!(
      title: 'Dune',
      author: 'Frank Herbert',
      genre: 'Sci-Fi',
      isbn: 'DASH-111',
      total_copies: 3
    )
  end

  let!(:book2) do
    Book.create!(
      title: 'Foundation',
      author: 'Isaac Asimov',
      genre: 'Sci-Fi',
      isbn: 'DASH-222',
      total_copies: 2
    )
  end

  let!(:due_today_borrowing) do
    Borrowing.create!(
      user: member,
      book: book1,
      borrowed_at: 10.days.ago,
      due_at: Time.zone.today.end_of_day
    )
  end

  let!(:overdue_borrowing) do
    Borrowing.create!(
      user: member,
      book: book2,
      borrowed_at: 20.days.ago,
      due_at: 5.days.ago
    )
  end

  let(:librarian_headers) do
    librarian.regenerate_auth_token!
    { 'Authorization' => librarian.auth_token }
  end

  let(:member_headers) do
    member.regenerate_auth_token!
    { 'Authorization' => member.auth_token }
  end

  it 'returns librarian dashboard with stats' do
    get '/api/v1/dashboard', headers: librarian_headers

    expect(response).to have_http_status(:ok)
    json = JSON.parse(response.body)

    expect(json['role']).to eq('librarian')
    expect(json['stats']['total_books']).to eq(2)
    expect(json['stats']['total_borrowed_books']).to eq(2)
    expect(json['books_due_today'].size).to eq(1)
    expect(json['members_with_overdue'].size).to eq(1)
  end

  it 'returns member dashboard with their borrowings and overdue info' do
    get '/api/v1/dashboard', headers: member_headers

    expect(response).to have_http_status(:ok)
    json = JSON.parse(response.body)

    expect(json['role']).to eq('member')
    expect(json['stats']['total_borrowed']).to eq(2)
    expect(json['stats']['overdue_count']).to eq(1)

    borrowing_ids = json['borrowings'].map { |b| b['id'] }
    expect(borrowing_ids).to include(due_today_borrowing.id, overdue_borrowing.id)
  end
end
