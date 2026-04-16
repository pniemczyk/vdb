# frozen_string_literal: true

require 'vdb/version'
require 'vdb/config'
require 'vdb/installer'
require 'vdb/engine'

module Vdb
  class << self
    def configure
      yield config
    end

    def config
      @config ||= Config.new
    end

    def reset_config!
      @config = Config.new
    end
  end
end
