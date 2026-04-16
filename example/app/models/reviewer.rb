# frozen_string_literal: true

class Reviewer < ApplicationRecord
  belongs_to :user
  has_many   :reviews, dependent: :destroy

  validates :specialization, presence: true
end
