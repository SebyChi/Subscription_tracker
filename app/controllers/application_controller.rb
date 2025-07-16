class ApplicationController < ActionController::Base
  include Authentication
  skip_before_action :require_authentication, only: [ :main, :welcome ]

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

  def main
  end


  private

  def user_for_paper_trail
    current_user&.email_address || "Unknown user"
  end

  def current_user
    return @current_user if defined?(@current_user)
    @current_user = Current.session&.user
  end
end
