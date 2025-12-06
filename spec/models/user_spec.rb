require 'rails_helper'

RSpec.describe User, type: :model do
  it 'is valid with name, email, password, and role' do
    user = User.new(
      name: 'Alice',
      email: 'alice@example.com',
      password: 'password',
      role: :member
    )

    expect(user).to be_valid
  end

  it 'requires unique email' do
    User.create!(
      name: 'Bob',
      email: 'bob@example.com',
      password: 'password',
      role: :member
    )

    user = User.new(
      name: 'Another Bob',
      email: 'bob@example.com',
      password: 'password',
      role: :librarian
    )

    expect(user).not_to be_valid
  end

  it 'generates an auth_token on create' do
    user = User.create!(
      name: 'Token User',
      email: 'token@example.com',
      password: 'password',
      role: :member
    )

    expect(user.auth_token).to be_present
  end
end
