module Api
  module V1
    class SessionsController < ApplicationController
      skip_before_action :authenticate_user!, only: :create

      def create
        user = User.find_by(email: params[:email])

        if user&.authenticate(params[:password])
          user.regenerate_auth_token!
          render json: {
            id: user.id,
            name: user.name,
            email: user.email,
            role: user.role,
            auth_token: user.auth_token
          }, status: :ok
        else
          render json: { error: 'Invalid email or password' }, status: :unauthorized
        end
      end

      def destroy
        current_user&.regenerate_auth_token!
        head :no_content
      end
    end
  end
end
