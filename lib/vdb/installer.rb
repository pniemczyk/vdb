# frozen_string_literal: true

module Vdb
  # Handles the `rails vdb:install` setup steps.
  # Keeps rake task logic out of the .rake file so it is testable.
  class Installer
    MOUNT_SNIPPET = <<~RUBY.freeze
      \n  # vdb — interactive database ERD (development only)
        mount Vdb::Engine, at: '/dev/erd' if Rails.env.development?
    RUBY

    INITIALIZER_CONTENT = <<~RUBY.freeze
      # frozen_string_literal: true

      # vdb — interactive database ERD visualiser
      # Mount point is configured in config/routes.rb.
      # Remove this file and the mount if you no longer need the ERD.
      #
      # Docs: https://github.com/pniemczyk/vdb
      return unless Rails.env.development?

      Vdb.configure do |c|
        # HTTP Basic Auth — leave username nil to disable.
        # c.username = ENV.fetch('VDB_USER', nil)
        # c.password = ENV.fetch('VDB_PASS', nil)

        # Additional schema files to show as tabs (label => path).
        # nil resolves automatically to db/schema.rb.
        c.databases = {
          'primary' => nil
          # 'audit' => Rails.root.join('db', 'audit_schema.rb')
        }

        # Title shown in the browser tab and page header.
        # c.title = 'Database ERD'
      end
    RUBY

    def initialize(app_root)
      @root = Pathname.new(app_root)
    end

    def run
      mount_engine
      create_initializer
      print_summary
    end

    private

    # ── routes.rb ────────────────────────────────────────────────────────

    def mount_engine
      routes_file = @root.join('config', 'routes.rb')

      unless routes_file.exist?
        warn_line 'config/routes.rb not found — skipping route mount.'
        return
      end

      content = routes_file.read

      if content.include?('Vdb::Engine')
        skip_line 'config/routes.rb already contains Vdb::Engine mount — skipping.'
        return
      end

      # Insert the mount just before the closing `end` of the draw block.
      updated = content.sub(/^end\s*\z/, "#{MOUNT_SNIPPET}end\n")

      if updated == content
        warn_line 'Could not find a suitable insertion point in config/routes.rb.'
        warn_line "Add this manually inside your routes.draw block:\n"
        warn_line "  mount Vdb::Engine, at: '/dev/erd' if Rails.env.development?\n"
        return
      end

      routes_file.write(updated)
      ok_line 'Mounted Vdb::Engine at /dev/erd in config/routes.rb'
    end

    # ── initializer ───────────────────────────────────────────────────────

    def create_initializer
      initializer_file = @root.join('config', 'initializers', 'vdb.rb')

      if initializer_file.exist?
        skip_line 'config/initializers/vdb.rb already exists — skipping.'
        return
      end

      initializer_file.write(INITIALIZER_CONTENT)
      ok_line 'Created config/initializers/vdb.rb'
    end

    # ── summary ───────────────────────────────────────────────────────────

    def print_summary
      puts
      puts cyan('  vdb installed successfully!')
      puts
      puts '  Visit the ERD at:'
      puts cyan('    http://localhost:3000/dev/erd')
      puts
      puts '  To customise (auth, extra schemas, title) edit:'
      puts cyan('    config/initializers/vdb.rb')
      puts
      puts '  Security reminder:'
      puts yellow('    The engine is guarded by `if Rails.env.development?`.')
      puts yellow('    Do not remove that guard or mount it in production without auth.')
      puts
    end

    # ── output helpers ────────────────────────────────────────────────────

    def ok_line(msg)
      puts "  #{green('✓')}  #{msg}"
    end

    def skip_line(msg)
      puts "  #{yellow('-')}  #{msg}"
    end

    def warn_line(msg)
      puts "  #{yellow('!')}  #{msg}"
    end

    def green(str)  = colorize(str, 32)
    def yellow(str) = colorize(str, 33)
    def cyan(str)   = colorize(str, 36)

    def colorize(str, code)
      $stdout.isatty ? "\e[#{code}m#{str}\e[0m" : str
    end
  end
end
