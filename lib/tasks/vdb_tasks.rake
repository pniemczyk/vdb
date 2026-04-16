# frozen_string_literal: true

namespace :vdb do
  desc 'Install vdb: mount the engine in routes.rb and create config/initializers/vdb.rb'
  task :install do
    installer = Vdb::Installer.new(Rails.root)
    installer.run
  end
end
