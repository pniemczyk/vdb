# frozen_string_literal: true

module Vdb
  class ErdController < ApplicationController
    skip_before_action :verify_authenticity_token, only: [:parse]

    def index
      @database     = valid_databases.key?(params[:database]) ? params[:database] : valid_databases.keys.first
      schema        = read_schema(@database)
      @initial_graph = Vdb::SchemaToGraph.call(schema).to_json
      @databases    = valid_databases.keys
      @title        = Vdb.config.title
    end

    def parse
      schema = params[:schema].to_s
      graph  = Vdb::SchemaToGraph.call(schema)
      render json: graph
    rescue StandardError => e
      render json: { error: e.message }, status: :unprocessable_entity
    end

    private

    def valid_databases
      @valid_databases ||= begin
        cfg = Vdb.config.databases
        cfg.transform_values { |path| resolve_path(path) }
           .select { |_label, path| path.exist? }
      end
    end

    # Resolve nil (auto) to the host app's db/schema.rb, or coerce a string/Pathname.
    def resolve_path(path)
      if path.nil?
        Rails.root.join('db', 'schema.rb')
      else
        Pathname.new(path)
      end
    end

    def read_schema(database)
      path = valid_databases[database]
      path&.exist? ? path.read : ''
    end
  end
end
