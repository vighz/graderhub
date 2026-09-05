class AuthController < ApplicationController
  def login
    # Render custom login view
  end

  def signup
    @user = User.new
    # Render custom signup view
  end

  def reset
    # Render custom reset view
  end
end