require 'rails_helper'

RSpec.describe 'Books API', type: :request do
  let!(:librarian) do
    User.create!(
      name: 'Libby',
      email: 'libby@example.com',
      password: 'password',
      role: :librarian
    )
  end

  let!(:member) do
    User.create!(
      name: 'Mia',
      email: 'mia@example.com',
      password: 'password',
      role: :member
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

  describe 'POST /api/v1/books' do
    let(:valid_params) do
      {
        book: {
          title: 'Dune',
          author: 'Frank Herbert',
          genre: 'Sci-Fi',
          isbn: '123',
          total_copies: 3
        }
      }
    end

    it 'allows librarians to create books' do
      post '/api/v1/books', params: valid_params, headers: librarian_headers

      expect(response).to have_http_status(:created)
      json = JSON.parse(response.body)
      expect(json['title']).to eq('Dune')
    end

    it 'forbids members from creating books' do
      post '/api/v1/books', params: valid_params, headers: member_headers

      expect(response).to have_http_status(:forbidden)
    end
  end

  describe 'GET /api/v1/books with search' do
    let!(:book1) { Book.create!(title: 'Dune', author: 'Frank Herbert', genre: 'Sci-Fi', isbn: '111', total_copies: 2) }
    let!(:book2) { Book.create!(title: 'Foundation', author: 'Isaac Asimov', genre: 'Sci-Fi', isbn: '222', total_copies: 1) }

    it 'returns books matching query' do
      get '/api/v1/books', params: { q: 'dune' }, headers: member_headers

      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json.size).to eq(1)
      expect(json.first['title']).to eq('Dune')
    end
  end
end
