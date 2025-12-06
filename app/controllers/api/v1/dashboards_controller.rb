module Api
  module V1
    class DashboardsController < ApplicationController
      def show
        if current_user.librarian?
          render json: librarian_dashboard_payload, status: :ok
        else
          render json: member_dashboard_payload, status: :ok
        end
      end

      private

      def librarian_dashboard_payload
        today_range = Time.zone.today.all_day

        total_books = Book.count
        total_borrowed_books = Borrowing.active.count

        books_due_today = Borrowing.active
                                   .where(due_at: today_range)
                                   .includes(:book, :user)

        members_with_overdue = User.member
                                   .joins(:borrowings)
                                   .merge(Borrowing.overdue)
                                   .distinct

        {
          role: 'librarian',
          stats: {
            total_books: total_books,
            total_borrowed_books: total_borrowed_books,
            books_due_today_count: books_due_today.count,
            members_with_overdue_count: members_with_overdue.count
          },
          books_due_today: books_due_today.map do |b|
            {
              borrowing_id: b.id,
              book: {
                id: b.book.id,
                title: b.book.title,
                author: b.book.author
              },
              member: {
                id: b.user.id,
                name: b.user.name,
                email: b.user.email
              },
              due_at: b.due_at
            }
          end,
          members_with_overdue: members_with_overdue.map do |member|
            {
              id: member.id,
              name: member.name,
              email: member.email,
              overdue_borrowings_count: member.borrowings.overdue.count
            }
          end
        }
      end

      def member_dashboard_payload
        borrowings = current_user.borrowings.includes(:book)

        active_borrowings = borrowings.active
        overdue_borrowings = borrowings.overdue

        {
          role: 'member',
          stats: {
            total_borrowed: borrowings.count,
            currently_borrowed: active_borrowings.count,
            overdue_count: overdue_borrowings.count
          },
          borrowings: borrowings.order(borrowed_at: :desc).map do |b|
            {
              id: b.id,
              book: {
                id: b.book.id,
                title: b.book.title,
                author: b.book.author,
                genre: b.book.genre
              },
              borrowed_at: b.borrowed_at,
              due_at: b.due_at,
              returned_at: b.returned_at,
              overdue: b.returned_at.nil? && b.due_at.present? && b.due_at < Time.current
            }
          end
        }
      end
    end
  end
end
