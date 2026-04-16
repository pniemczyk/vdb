# frozen_string_literal: true

require_relative 'lib/vdb/version'

Gem::Specification.new do |spec|
  spec.name        = 'vdb'
  spec.version     = Vdb::VERSION
  spec.authors     = ['Pawel Niemczyk']
  spec.email       = ['pniemczyk.info@gmail.com']
  spec.license     = 'MIT'

  spec.summary     = 'Interactive database ERD visualiser for Rails — development only.'
  spec.description = <<~DESC
    vdb mounts a self-contained D3-powered entity-relationship diagram at any
    path in your Rails app. It reads db/schema.rb (and any additional schema files
    you configure), infers FK relationships, and renders an interactive force-directed
    graph with search, zoom, drag-to-rearrange, and position persistence.

    Ships with zero asset-pipeline dependencies — D3 and Stimulus are loaded from CDN.
    Recommended for development environments only.
  DESC

  spec.homepage              = 'https://github.com/pniemczyk/vdb'
  spec.required_ruby_version = '>= 3.1'

  spec.metadata = {
    'homepage_uri'          => 'https://github.com/pniemczyk/vdb',
    'source_code_uri'       => 'https://github.com/pniemczyk/vdb',
    'documentation_uri'     => 'https://pniemczyk.github.io/vdb/',
    'changelog_uri'         => 'https://github.com/pniemczyk/vdb/blob/main/CHANGELOG.md',
    'rubygems_mfa_required' => 'true'
  }

  # Only ship the engine source — docs/ and example/ are intentionally excluded.
  spec.files = Dir['{app,config,lib}/**/*', 'LICENSE', 'README.md']
  spec.require_paths = ['lib']

  spec.add_dependency 'rails', '>= 7.0', '< 9'
end
