require 'rails_helper'

RSpec.describe 'Authentication', type: :request do
  describe 'POST /api/v1/users' do
    it 'creates a user and returns an auth token' do
      post '/api/v1/users', params: {
        user: {
          name: 'Alice',
          email: 'alice@example.com',
          password: 'password',
          password_confirmation: 'password',
          role: 'member'
        }
      }

      expect(response).to have_http_status(:created)
      json = JSON.parse(response.body)
      expect(json['auth_token']).to be_present
    end
  end

  describe 'POST /api/v1/session' do
    let!(:user) do
      User.create!(
        name: 'Bob',
        email: 'bob@example.com',
        password: 'password',
        role: :member
      )
    end

    it 'returns an auth token for valid credentials' do
      post '/api/v1/session', params: { email: 'bob@example.com', password: 'password' }

      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json['auth_token']).to be_present
    end

    it 'returns unauthorized for invalid credentials' do
      post '/api/v1/session', params: { email: 'bob@example.com', password: 'wrong' }

      expect(response).to have_http_status(:unauthorized)
    end
  end
end
