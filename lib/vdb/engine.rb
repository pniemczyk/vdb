# frozen_string_literal: true

require 'rails/engine'

module Vdb
  class Engine < ::Rails::Engine
    isolate_namespace Vdb

    initializer 'vdb.autoload', before: :set_autoload_paths do |app|
      app.config.autoload_paths << root.join('app', 'services')
    end

    rake_tasks do
      load File.expand_path('../tasks/vdb_tasks.rake', __dir__)
    end
  end
end
