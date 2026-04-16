# frozen_string_literal: true

Vdb::Engine.routes.draw do
  root to: 'erd#index'
  post 'parse', to: 'erd#parse', as: :parse
end
