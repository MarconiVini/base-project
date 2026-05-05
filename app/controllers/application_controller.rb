class ApplicationController < ActionController::Base
  layout :determine_layout

  private

  def after_sign_in_path_for(resource)
    if resource&.profile&.admin?
      admin_root_path
    else
      super
    end
  end

  def determine_layout
    return "devise" if devise_controller?
    "application"
  end

  allow_browser versions: :modern
  stale_when_importmap_changes
end
