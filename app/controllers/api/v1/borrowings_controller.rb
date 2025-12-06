module Api
  module V1
    class BorrowingsController < ApplicationController
      before_action :set_borrowing, only: [:update]

      def index
        borrowings = current_user.borrowings.includes(:book)
        render json: borrowings.as_json(include: :book), status: :ok
      end

      def create
        if current_user.librarian?
          render json: { error: 'Only members can borrow books' }, status: :forbidden and return
        end

        book = Book.find(params[:book_id])

        borrowing = Borrowing.new(
          user: current_user,
          book: book,
          borrowed_at: Time.current,
          due_at: 2.weeks.from_now
        )

        if borrowing.save
          render json: borrowing.as_json(include: :book), status: :created
        else
          render json: { errors: borrowing.errors.full_messages }, status: :unprocessable_entity
        end
      end

      def update
        require_librarian!
        if @borrowing.returned_at.present?
          render json: { error: 'Already returned' }, status: :unprocessable_entity
          return
        end

        if @borrowing.update(returned_at: Time.current)
          render json: @borrowing.as_json(include: :book), status: :ok
        else
          render json: { errors: @borrowing.errors.full_messages }, status: :unprocessable_entity
        end
      end

      private

      def set_borrowing
        @borrowing = Borrowing.find(params[:id])
      rescue ActiveRecord::RecordNotFound
        render json: { error: 'Borrowing not found' }, status: :not_found
      end
    end
  end
end
