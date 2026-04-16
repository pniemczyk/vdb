# frozen_string_literal: true

return unless Rails.env.development?

Vdb.configure do |c|
  # Leave username nil to disable HTTP Basic Auth in development
  c.username = nil
  c.password = nil

  # Visualise the primary schema (nil auto-resolves to db/schema.rb)
  c.databases = {
    'primary' => nil
  }

  c.title = 'Blog ERD — vdb example'
end
