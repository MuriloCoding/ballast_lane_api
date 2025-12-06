puts 'Clearing existing data...'

Borrowing.destroy_all
Book.destroy_all
User.destroy_all

puts 'Creating users...'

User.create!(
  name: 'Libby Librarian',
  email: 'librarian@example.com',
  password: 'password',
  role: :librarian
)

member1 = User.create!(
  name: 'Mia Member',
  email: 'member1@example.com',
  password: 'password',
  role: :member
)

member2 = User.create!(
  name: 'Bruno Bookworm',
  email: 'member2@example.com',
  password: 'password',
  role: :member
)

puts 'Creating books...'

book1 = Book.create!(
  title: 'Clean Code',
  author: 'Robert C. Martin',
  genre: 'Programming',
  isbn: '9780132350884',
  total_copies: 5
)

book2 = Book.create!(
  title: 'Dune',
  author: 'Frank Herbert',
  genre: 'Sci-Fi',
  isbn: '9780441172719',
  total_copies: 3
)

book3 = Book.create!(
  title: 'The Pragmatic Programmer',
  author: 'Andrew Hunt, David Thomas',
  genre: 'Programming',
  isbn: '9780201616224',
  total_copies: 2
)

book4 = Book.create!(
  title: 'Sapiens',
  author: 'Yuval Noah Harari',
  genre: 'History',
  isbn: '9780062316097',
  total_copies: 4
)

puts 'Creating borrowings...'

now = Time.current

Borrowing.create!(
  user: member1,
  book: book1,
  borrowed_at: now - 3.days,
  due_at: now + 11.days
)

Borrowing.create!(
  user: member1,
  book: book2,
  borrowed_at: now - 20.days,
  due_at: now - 6.days
)

Borrowing.create!(
  user: member2,
  book: book3,
  borrowed_at: now - 14.days,
  due_at: Time.zone.today.end_of_day
)

Borrowing.create!(
  user: member2,
  book: book4,
  borrowed_at: now - 30.days,
  due_at: now - 16.days,
  returned_at: now - 15.days
)

puts 'Seed data created.'
puts 'Demo credentials:'
puts '- Librarian: librarian@example.com / password'
puts '- Member 1: member1@example.com / password'
puts '- Member 2: member2@example.com / password'
