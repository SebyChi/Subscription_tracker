class ApplicationController < ActionController::Base
  include Authentication
  skip_before_action :require_authentication, only: [ :main, :welcome ]
  around_action :set_time_zone
  before_action :set_locale

  allow_browser versions: :modern
  before_action :set_paper_trail_whodunnit
  helper_method :current_user

  def welcome
    if current_user
      redirect_to dashboard_path
    else
      redirect_to main_path
    end
  end

  def main
    if current_user
      redirect_to dashboard_path
    end
  end

  private

  def user_for_paper_trail
    current_user&.email_address || "Unknown user"
  end

  def current_user
    return @current_user if defined?(@current_user)

    Current.session ||= Session.find_by(id: cookies.signed[:session_id]) if cookies.signed[:session_id]
    @current_user = Current.session&.user
  end

  def set_time_zone(&block)
    Time.use_zone(current_user&.preferred_timezone || "UTC", &block)
  end

  def set_locale
    I18n.locale = current_user&.preferred_language || I18n.default_locale
  end
end
