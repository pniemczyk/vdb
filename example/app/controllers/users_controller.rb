# frozen_string_literal: true

class UsersController < ApplicationController
  def index
    @users = User.includes(:reviewer, :posts).order(:name)
  end

  def show
    @user = User.includes(:reviewer, :posts, :comments).find(params[:id])
  end
end
