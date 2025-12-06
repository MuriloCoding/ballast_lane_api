module Api
  module V1
    class UsersController < ApplicationController
      skip_before_action :authenticate_user!, only: :create

      def create
        user = User.new(user_params)

        if user.save
          render json: {
            id: user.id,
            name: user.name,
            email: user.email,
            role: user.role,
            auth_token: user.auth_token
          }, status: :created
        else
          render json: { errors: user.errors.full_messages }, status: :unprocessable_entity
        end
      end

      private

      def user_params
        params.require(:user).permit(:name, :email, :password, :password_confirmation, :role)
      end
    end
  end
end
