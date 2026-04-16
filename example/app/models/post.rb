# frozen_string_literal: true

class Post < ApplicationRecord
  belongs_to :user
  has_many   :reviews,   dependent: :destroy
  has_many   :comments,  dependent: :destroy
  has_many   :post_tags, dependent: :destroy
  has_many   :tags,      through: :post_tags

  validates :title, presence: true
  validates :status, inclusion: { in: %w[draft published archived] }, allow_nil: true
end
