# frozen_string_literal: true

class Review < ApplicationRecord
  belongs_to :post
  belongs_to :reviewer

  validates :rating,  numericality: { in: 1..5 }, allow_nil: true
  validates :content, presence: true
end
