# frozen_string_literal: true

# This file should ensure the existence of records required to run the application
# in every environment. The code here should be idempotent so it can be executed
# at any point in every environment.
#
# Run with:  bin/rails db:seed

puts "Seeding example data..."

# ── Tags ──────────────────────────────────────────────────────────────────────
tags = [
  { name: 'Ruby',        slug: 'ruby',        color: '#cc342d' },
  { name: 'Rails',       slug: 'rails',       color: '#d30001' },
  { name: 'Performance', slug: 'performance', color: '#f59e0b' },
  { name: 'Database',    slug: 'database',    color: '#3b82f6' },
  { name: 'Testing',     slug: 'testing',     color: '#10b981' },
  { name: 'Security',    slug: 'security',    color: '#8b5cf6' },
].map do |attrs|
  Tag.find_or_create_by!(name: attrs[:name]) do |t|
    t.slug  = attrs[:slug]
    t.color = attrs[:color]
  end
end

ruby_tag, rails_tag, perf_tag, db_tag, testing_tag, security_tag = tags

# ── Users ─────────────────────────────────────────────────────────────────────
alice = User.find_or_create_by!(email: 'alice@example.com') do |u|
  u.name  = 'Alice Hartman'
  u.bio   = 'Senior Rails developer. I write about clean architecture and testing.'
  u.role  = 'author'
end

bob = User.find_or_create_by!(email: 'bob@example.com') do |u|
  u.name  = 'Bob Chen'
  u.bio   = 'Full-stack engineer with a passion for performance.'
  u.role  = 'author'
end

carol = User.find_or_create_by!(email: 'carol@example.com') do |u|
  u.name  = 'Carol Obi'
  u.bio   = 'Database specialist and Rails contributor.'
  u.role  = 'editor'
end

dave = User.find_or_create_by!(email: 'dave@example.com') do |u|
  u.name  = 'Dave Kowalski'
  u.bio   = 'Security researcher and Rubyist.'
  u.role  = 'author'
end

# ── Reviewers ─────────────────────────────────────────────────────────────────
bob_reviewer = Reviewer.find_or_create_by!(user: bob) do |r|
  r.specialization = 'Performance & Profiling'
  r.bio            = 'Benchmarking Rails apps since 2015.'
  r.rating         = 4.8
  r.verified_at    = 2.months.ago
end

carol_reviewer = Reviewer.find_or_create_by!(user: carol) do |r|
  r.specialization = 'Database & Active Record'
  r.bio            = 'Author of several PostgreSQL optimization guides.'
  r.rating         = 4.9
  r.verified_at    = 6.months.ago
end

dave_reviewer = Reviewer.find_or_create_by!(user: dave) do |r|
  r.specialization = 'Security & Authentication'
  r.bio            = 'Contributed patches to Devise and Rack.'
  r.rating         = 4.7
  r.verified_at    = 3.months.ago
end

# ── Posts ─────────────────────────────────────────────────────────────────────
post1 = Post.find_or_create_by!(title: 'Understanding N+1 Queries in Rails') do |p|
  p.user         = alice
  p.status       = 'published'
  p.published_at = 3.weeks.ago
  p.featured     = true
  p.body         = <<~BODY
    N+1 queries are one of the most common performance problems in Rails apps.
    They happen when you load a collection and then make an additional query
    for each record — N extra queries on top of the first one.

    The solution is eager loading with `includes`, `preload`, or `eager_load`,
    each with its own trade-offs depending on your access pattern.
  BODY
end

post2 = Post.find_or_create_by!(title: 'A Practical Guide to RSpec Shared Examples') do |p|
  p.user         = alice
  p.status       = 'published'
  p.published_at = 1.week.ago
  p.featured     = false
  p.body         = <<~BODY
    Shared examples in RSpec let you define a suite of tests once and run
    them against multiple subjects. This is invaluable when you have several
    classes that must satisfy the same interface.

    In this post we'll build a real-world shared example for "acts as taggable"
    behaviour across three different models.
  BODY
end

post3 = Post.find_or_create_by!(title: 'PostgreSQL Indexing Strategies for Rails') do |p|
  p.user         = bob
  p.status       = 'published'
  p.published_at = 2.days.ago
  p.featured     = true
  p.body         = <<~BODY
    Choosing the right index type — B-tree, GIN, GiST, or partial — can make
    the difference between a sub-millisecond query and a full table scan.
    We'll walk through common Rails scenarios and the indexes that match them.
  BODY
end

post4 = Post.find_or_create_by!(title: 'Securing Rails APIs with JWT and Devise') do |p|
  p.user         = dave
  p.status       = 'draft'
  p.published_at = nil
  p.featured     = false
  p.body         = <<~BODY
    JWT tokens are stateless and portable, but they come with trade-offs around
    revocation. This draft explores integrating Devise with a JWT strategy that
    still allows token invalidation via a denylist table.
  BODY
end

# ── Post ↔ Tag joins ──────────────────────────────────────────────────────────
[[post1, [rails_tag, db_tag, perf_tag]],
 [post2, [ruby_tag, rails_tag, testing_tag]],
 [post3, [db_tag, perf_tag, rails_tag]],
 [post4, [security_tag, rails_tag, ruby_tag]]].each do |post, post_tags|
  post_tags.each do |tag|
    PostTag.find_or_create_by!(post: post, tag: tag)
  end
end

# ── Reviews ───────────────────────────────────────────────────────────────────
Review.find_or_create_by!(post: post1, reviewer: carol_reviewer) do |r|
  r.rating     = 5
  r.content    = 'Excellent explanation of eager loading strategies. The comparison table is spot on.'
  r.approved   = true
  r.approved_at = 2.weeks.ago
end

Review.find_or_create_by!(post: post1, reviewer: dave_reviewer) do |r|
  r.rating     = 4
  r.content    = 'Good coverage. Would love to see a section on bullet gem integration.'
  r.approved   = true
  r.approved_at = 2.weeks.ago
end

Review.find_or_create_by!(post: post2, reviewer: carol_reviewer) do |r|
  r.rating     = 5
  r.content    = 'Best shared examples guide I\'ve read. Practical and concise.'
  r.approved   = true
  r.approved_at = 5.days.ago
end

Review.find_or_create_by!(post: post3, reviewer: bob_reviewer) do |r|
  r.rating     = 5
  r.content    = 'Solid benchmarks. The partial index section deserves its own post.'
  r.approved   = false
  r.approved_at = nil
end

# ── Comments ──────────────────────────────────────────────────────────────────
c1 = Comment.find_or_create_by!(post: post1, user: bob, parent_id: nil) do |c|
  c.body = 'Great post, Alice! One thing to add: `eager_load` generates a LEFT JOIN which can cause row duplication with `has_many`.'
end

Comment.find_or_create_by!(post: post1, user: alice, parent_id: c1.id) do |c|
  c.body = 'Totally right, Bob. I\'ll add a note about using `distinct` or switching to `preload` in those cases.'
end

Comment.find_or_create_by!(post: post2, user: dave, parent_id: nil) do |c|
  c.body = 'The `shared_examples_for` with `it_behaves_like` pattern is a game changer. Thanks for the clear breakdown.'
end

Comment.find_or_create_by!(post: post3, user: carol, parent_id: nil) do |c|
  c.body = 'The GIN index section is gold. Most Rails devs don\'t know these exist until they\'re debugging a slow JSONB query.'
end

puts "Done! Created:"
puts "  #{User.count} users"
puts "  #{Reviewer.count} reviewers"
puts "  #{Post.count} posts"
puts "  #{Tag.count} tags"
puts "  #{Review.count} reviews"
puts "  #{Comment.count} comments"
puts "  #{PostTag.count} post-tag joins"
puts "\nVisit http://localhost:3000 and http://localhost:3000/dev/erd"
