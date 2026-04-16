# frozen_string_literal: true

class PostsController < ApplicationController
  def index
    @posts = Post.includes(:user, :tags, :reviews).order(created_at: :desc)
  end

  def show
    @post = Post.includes(:user, :tags, :reviews, :comments).find(params[:id])
  end
end
