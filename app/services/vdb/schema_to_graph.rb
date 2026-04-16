# frozen_string_literal: true

# Parses Rails schema.rb content into a graph suitable for D3 force-directed rendering.
# Returns { nodes: [{id, fields}], links: [{from, to, fromCard, toCard}] }
module Vdb
  class SchemaToGraph
    EXCLUDED_TABLES = %w[
      active_storage_attachments active_storage_blobs active_storage_variant_records
      action_text_rich_texts ar_internal_metadata schema_migrations
      solid_cache_entries solid_queue_jobs solid_queue_scheduled_executions
      solid_queue_claimed_executions solid_queue_failed_executions solid_queue_pauses
      solid_queue_processes solid_queue_ready_executions solid_queue_recurring_executions
      solid_queue_recurring_tasks solid_queue_semaphores solid_cable_messages
    ].freeze

    def self.call(schema_rb)
      new(schema_rb).call
    end

    def initialize(schema_rb)
      @schema_rb = schema_rb.to_s
      @tables = {}   # name => { fields: [[col, type]], unique_cols: Set, explicit_fks: [] }
      @fk_links = [] # { from:, to: }
    end

    def call
      parse!
      infer_foreign_keys!
      { nodes: build_nodes, links: build_links }
    end

    private

    def parse!
      current_table = nil

      @schema_rb.each_line do |line|
        line = line.strip

        if (m = line.match(/\bcreate_table\s+"([^"]+)"/))
          name = m[1]
          next if excluded?(name)

          current_table = name
          @tables[name] ||= { fields: [], unique_cols: Set.new, explicit_fks: [] }

        elsif line == 'end'
          current_table = nil

        elsif current_table
          table = @tables[current_table]

          if (m = line.match(/\bt\.(\w+)\s+[":](\w+)/))
            type = m[1]
            col  = m[2]
            next if type == 'index'

            table[:fields] << [col, type]

            if type == 'references' && line.include?('foreign_key: true')
              target = col.delete_suffix('_id').pluralize
              table[:explicit_fks] << target
            end

            table[:unique_cols].add(col) if line.include?('unique: true')

          elsif (m = line.match(/\bt\.index\s+\[([^\]]+)\].*unique:\s*true/))
            cols = m[1].scan(/["'](\w+)["']/).flatten
            cols.each { |c| table[:unique_cols].add(c) } if cols.length == 1
          end

        elsif (m = line.match(/\badd_foreign_key\s+"([^"]+)",\s*"([^"]+)"/))
          from_table = m[1]
          to_table   = m[2]
          next if excluded?(from_table) || excluded?(to_table)

          @fk_links << { from: from_table, to: to_table }

        elsif (m = line.match(/\badd_index\s+"([^"]+)",\s*\[([^\]]+)\].*unique:\s*true/))
          tbl  = m[1]
          cols = m[2].scan(/["'](\w+)["']/).flatten
          if @tables.key?(tbl) && cols.length == 1
            @tables[tbl][:unique_cols].add(cols.first)
          end
        end
      end
    end

    # Infers FK relationships from _id column naming conventions.
    def infer_foreign_keys!
      @tables.each do |table_name, data|
        data[:fields].each do |col, type|
          next unless col.end_with?('_id') || type == 'references'

          ref_name = col.delete_suffix('_id')
          target   = ref_name.pluralize

          next unless @tables.key?(target)
          next if @fk_links.any? { |l| l[:from] == table_name && l[:to] == target }

          @fk_links << { from: table_name, to: target }
        end
      end
    end

    def build_nodes
      @tables.map do |name, data|
        fields = data[:fields].map { |col, type| { name: col, type: type } }
        { id: name, fields: fields }
      end
    end

    def build_links
      @fk_links.uniq { |l| [l[:from], l[:to]] }.filter_map do |l|
        from_table = @tables[l[:from]]
        next unless from_table && @tables[l[:to]]

        fk_col_base = l[:to].singularize
        fk_col      = "#{fk_col_base}_id"
        unique       = from_table[:unique_cols].include?(fk_col)

        {
          from:     l[:from],
          to:       l[:to],
          fromCard: unique ? '1' : 'many',
          toCard:   '1'
        }
      end
    end

    def excluded?(name)
      EXCLUDED_TABLES.include?(name)
    end
  end
end
