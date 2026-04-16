# vdb Example App

A minimal Rails 8 blog application that demonstrates the **vdb** gem in a realistic schema.

## Schema

The app models a blogging platform with the following tables and relationships:

```
users ──< posts ──< reviews >── reviewers >── users
 │          │
 └──< comments
              │
         post_tags >── tags
```

| Table | Description |
|---|---|
| `users` | Authors, editors, and commenters |
| `posts` | Blog articles written by a user |
| `reviewers` | Expert reviewers — one per user (1:1 with users) |
| `reviews` | A reviewer's rating and content for a post |
| `comments` | Nested comments on posts (self-referential `parent_id`) |
| `tags` | Topic labels |
| `post_tags` | Join table connecting posts to tags |

## Quick Start

```bash
# Install dependencies
bundle install

# Create and migrate the database
bin/rails db:migrate

# Load sample data (users, posts, reviews, comments, tags)
bin/rails db:seed

# Start the server
bin/rails server
```

Then visit:

| URL | Description |
|---|---|
| `http://localhost:3000` | Posts index |
| `http://localhost:3000/users` | Users list |
| `http://localhost:3000/reviewers` | Reviewers list |
| `http://localhost:3000/dev/erd` | **Database ERD (vdb)** |

## How vdb is integrated

**`Gemfile`** — gem added to the `:development` group, referencing the parent directory:

```ruby
group :development do
  gem 'vdb', path: '..'
end
```

**`config/routes.rb`** — engine mounted at `/dev/erd`:

```ruby
mount Vdb::Engine, at: '/dev/erd'
```

**`config/initializers/vdb.rb`** — optional config with title override:

```ruby
return unless Rails.env.development?

Vdb.configure do |c|
  c.databases = { 'primary' => nil }  # nil auto-resolves to db/schema.rb
  c.title = 'Blog ERD — vdb example'
end
```

## Sample Data

`db/seeds.rb` creates a realistic dataset:

- **4 users** — Alice, Bob, Carol, Dave (authors / editor)
- **3 reviewers** — Bob (Performance & Profiling), Carol (Database & Active Record), Dave (Security)
- **4 posts** — Rails N+1 queries, RSpec shared examples, PostgreSQL indexing, JWT security (one is a draft)
- **6 tags** — Ruby, Rails, Performance, Database, Testing, Security
- **12 post-tag joins**
- **4 reviews** with ratings and approval status
- **4 comments** including a threaded reply
