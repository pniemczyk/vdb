# frozen_string_literal: true

module Vdb
  class ApplicationController < ActionController::Base
    protect_from_forgery with: :exception

    before_action :authenticate!

    private

    def authenticate!
      return if Vdb.config.username.blank?

      authenticate_or_request_with_http_basic('VDB') do |u, p|
        ActiveSupport::SecurityUtils.secure_compare(u.to_s, Vdb.config.username.to_s) &&
          ActiveSupport::SecurityUtils.secure_compare(p.to_s, Vdb.config.password.to_s)
      end
    end
  end
end
