module Admin
  class BaseController < ApplicationController
    layout "admin"

    before_action :authenticate_user!
    before_action :ensure_admin!

    private

    def ensure_admin!
      redirect_to root_path unless current_user&.profile&.admin?
    end
  end
end
