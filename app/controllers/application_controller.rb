class ApplicationController < ActionController::API
  before_action :authenticate_user!

  attr_reader :current_user

  private

  def authenticate_user!
    token = extract_token_from_header

    if token.blank?
      render json: { error: 'Unauthorized' }, status: :unauthorized and return
    end

    @current_user = User.find_by(auth_token: token)

    unless @current_user
      render json: { error: 'Unauthorized' }, status: :unauthorized
    end
  end

  def extract_token_from_header
    header = request.headers['Authorization']
    return if header.blank?

    parts = header.split
    if parts.size == 2
      parts.last
    else
      header
    end
  end

  def require_librarian!
    unless current_user&.librarian?
      render json: { error: 'Forbidden' }, status: :forbidden
    end
  end
end
