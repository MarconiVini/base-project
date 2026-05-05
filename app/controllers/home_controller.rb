class HomeController < ApplicationController
  def index
    @root_animation_enabled = Flipper.enabled?(:root_animation)
  end
end
