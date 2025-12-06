# Ballast Lane Library API

A simple **library management system** built with Ruby on Rails (API-only) for the technical interview exercise.

It covers:

- Authentication & Authorization
- Book management (CRUD + search)
- Borrowing & returning rules
- Dashboards for librarian and member users
- RESTful API endpoints for books and borrowings
- RSpec test suite
- Seed data with demo credentials

---

## Informal User Story

> Daniela is the librarian of a small, busy co-working library.  
> Every week, she needs to keep track of which books are available, which are overdue, and who needs a reminder.
>
> Murilo is a software engineer who uses the library to borrow programming books.  
> He doesn’t want to bother Daniela every time he needs to check whether a book is available or when it’s due.

**As Daniela (Librarian):**

- I want to log into a simple web interface and see:
    - how many books the library has,
    - how many are currently borrowed,
    - which books are due today,
    - and which members have overdue books,
- so that I can quickly follow up and keep the collection in good shape.

- I want to add, edit, and remove books
- so that the catalog is always up to date.

- I want to mark books as returned
- so that availability is accurate and members can borrow them again.

**As Murilo (Member):**

- I want to register and log in to the system
- so that I can see which books I’ve borrowed, when they are due, and which ones are overdue.

- I want to borrow books only when there is a copy available
- so that I don’t accidentally “borrow” something that can’t be reserved.

- I want to see a simple list of my active and past borrowings
- so that I can manage my reading and avoid overdue fines.

This API implements these flows and exposes them as endpoints for the future React frontend and Generative AI tools.

---

## Tech Stack

- Ruby on Rails (API mode)
- PostgreSQL
- RSpec for testing
- Token-based authentication (simple `auth_token` stored on the `User` model)

---

## Setup Instructions

### Prerequisites

- Ruby 3.x
- Rails 8.x
- PostgreSQL

### 1. Clone the repository

```bash
git clone git@github.com:<your-username>/ballast_lane_api.git
cd ballast_lane_api
```

### 2. Install dependencies

```bash
bundle install
```

### 3. Configure database

```bash
bin/rails db:create
bin/rails db:migrate
bin/rails db:seed
```

Seeding will create demo users, books and borrowings.

## Demo Credentials

From db/seeds.rb:
- Librarian
  - Email: librarian@example.com
  - Password: password
- Member 1
  - Email: member1@example.com
  - Password: password
- Member 2
  - Email: member2@example.com
  - Password: password

## Running the Application

Start the server:

```bash
bin/rails s
```

API will be available at http://localhost:3000.

## Running the Test Suite

RSpec is used for tests.

```bash
bundle exec rspec
```

There are specs for:
- User model and authentication flows
- Book model and authorization (librarian vs member)
- Borrowing rules (availability, no duplicate active borrowings)
- Dashboard endpoints for librarian and member roles

## Authentication

Authentication is token-based via the `auth_token` on the `User` model.

### Register

POST `/api/v1/users`

```json
{
  "user": {
    "name": "Mia Member",
    "email": "mia@example.com",
    "password": "password",
    "password_confirmation": "password",
    "role": "member"
  }
}
```

Response (201):

```json
{
  "id": 1,
  "name": "Mia Member",
  "email": "mia@example.com",
  "role": "member",
  "auth_token": "..."
}
```

### Login

POST `/api/v1/session`

```json
{
  "email": "librarian@example.com",
  "password": "password"
}
```

Response (201):

```json
{
  "id": 1,
  "name": "Libby Librarian",
  "email": "librarian@example.com",
  "role": "librarian",
  "auth_token": "..."
}
```

### Using the token

Send the token in the `Authorization` header:

```http request
Authorization: <AUTH_TOKEN>
```

`ApplicationController` accepts just the raw token, or `Bearer <token>` / `Token <token>` style.

## API Endpoints Overview

### Users & Sessions
- POST `/api/v1/users` – register (public)
- POST `/api/v1/session` – log in (public)
- DELETE `/api/v1/session` – log out (regenerates token, optional)

### Books (Librarian-only for write operations)
- GET `/api/v1/books` – list all books, supports `?q=` search by title/author/genre
- GET `/api/v1/books/:id` – show a single book
- POST `/api/v1/books` – librarian only, create book
- PUT/PATCH `/api/v1/books/:id` – librarian only, update book
- DELETE `/api/v1/books/:id` – librarian only, delete book

### Book fields:
- `title`, `author`, `genre`, `isbn`, `total_copies`, `available_copies`

### Borrowings
- GET `/api/v1/borrowings` – list current user’s borrowings
- POST `/api/v1/borrowings` – member only, borrow a book
  - expects `book_id` in the request body
- PUT/PATCH `/api/v1/borrowings/:id` – librarian only, mark as returned

### Rules enforced:
- A member cannot borrow a book when `available_copies` is `0`.
- A member cannot have more than one active borrowing for the same book.
- When a borrowing is created, `available_copie`s is decremented.
- When a borrowing is marked as returned, `available_copies` is incremented.

### Dashboard
- GET `/api/v1/dashboard`

Behavior depends on role:

#### Librarian dashboard payload

```json
{
  "role": "librarian",
  "stats": {
    "total_books": 4,
    "total_borrowed_books": 3,
    "books_due_today_count": 1,
    "members_with_overdue_count": 1
  },
  "books_due_today": [
    {
      "borrowing_id": 3,
      "book": { "id": 3, "title": "The Pragmatic Programmer", "author": "..." },
      "member": { "id": 2, "name": "Bruno Bookworm", "email": "member2@example.com" },
      "due_at": "..."
    }
  ],
  "members_with_overdue": [
    {
      "id": 1,
      "name": "Mia Member",
      "email": "member1@example.com",
      "overdue_borrowings_count": 1
    }
  ]
}
```

#### Member dashboard payload

```json
{
  "role": "member",
  "stats": {
    "total_borrowed": 3,
    "currently_borrowed": 2,
    "overdue_count": 1
  },
  "borrowings": [
    {
      "id": 1,
      "book": {
        "id": 1,
        "title": "Clean Code",
        "author": "Robert C. Martin",
        "genre": "Programming"
      },
      "borrowed_at": "...",
      "due_at": "...",
      "returned_at": null,
      "overdue": false
    }
  ]
}
```


