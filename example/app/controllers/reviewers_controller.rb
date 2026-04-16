# frozen_string_literal: true

class ReviewersController < ApplicationController
  def index
    @reviewers = Reviewer.includes(:user, :reviews).order(created_at: :desc)
  end

  def show
    @reviewer = Reviewer.includes(:user, :reviews).find(params[:id])
  end
end
