# frozen_string_literal: true

class Dev::AutoLoginsController < ApplicationController
  # Security: This controller only works in development and test environments
  before_action :ensure_development_or_test_environment

  skip_before_action :authenticate_user!, raise: false

  def new
    # Renders the auto-login form (development only)
  end

  def create
    user = User.find_by(email: params[:email])

    if user
      sign_in(user)
      redirect_to after_sign_in_path_for(user), notice: "Auto-login realizado como #{user.email}"
    else
      redirect_to dev_auto_login_path, alert: "Usuário não encontrado: #{params[:email]}"
    end
  end

  private

  def ensure_development_or_test_environment
    unless Rails.env.development? || Rails.env.test?
      render plain: "404 Not Found", status: :not_found
    end
  end
end
