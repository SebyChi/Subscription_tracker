class ApplicationController < ActionController::Base
  include Authentication

  allow_unauthenticated_access only: [ :main ]

  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern
  before_action :set_paper_trail_whodunnit
  helper_method :current_user

  def welcome
    if current_user
      redirect_to subscriptions_path
    else
      redirect_to main_path
    end
  end


  private

  def current_user
    @current_user ||= User.find_by(id: session[:user_id])
  end

  def user_for_paper_trail
    current_user ? current_user.email_address : "Anonymous"
  end
end
