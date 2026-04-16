# frozen_string_literal: true

module Vdb
  # Configuration for the vdb engine.
  #
  # @example Minimal setup (no auth)
  #   Vdb.configure do |c|
  #     # no-op — just mounting the engine is enough
  #   end
  #
  # @example With basic auth and a custom extra schema
  #   Vdb.configure do |c|
  #     c.username  = 'admin'
  #     c.password  = 'secret'
  #     c.databases = {
  #       'primary' => Rails.root.join('db', 'schema.rb'),
  #       'audit'   => Rails.root.join('db', 'audit_schema.rb')
  #     }
  #   end
  class Config
    # HTTP Basic Auth credentials. Leave nil to disable auth entirely.
    attr_accessor :username, :password

    # Hash of label => Pathname/String path to the schema.rb file.
    # Each entry becomes a tab in the ERD UI.
    # Defaults to the host app's primary schema.
    attr_accessor :databases

    # Page title shown in the browser tab and header.
    attr_accessor :title

    def initialize
      @username  = nil
      @password  = nil
      @databases = { 'primary' => nil } # nil = auto-resolve at request time
      @title     = 'Database ERD'
    end
  end
end
