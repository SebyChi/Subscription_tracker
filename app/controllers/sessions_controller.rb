class SessionsController < ApplicationController
  allow_unauthenticated_access only: %i[ new create destroy ]
  before_action :redirect_if_authenticated, only: [:new, :create]
  rate_limit to: 10, within: 3.minutes, only: :create, with: -> { redirect_to new_session_url, alert: "Try again later." }

  def index
    if authenticated?
      redirect_to subscriptions_path
    else
      redirect_to menu_path
    end
  end

  def new
  end

  def create
    if user = User.authenticate_by(params.permit(:email_address, :password))
      session[:user_id] = user.id
      start_new_session_for(user)
      redirect_to after_authentication_url
    else
      redirect_to new_session_path, alert: "Try another email address or password."
    end
  end

  def destroy
    terminate_session
    redirect_to menu_path
  end

  def redirect_if_authenticated
    return unless authenticated?

    flash[:alert] = t("auth.session.already_signed_in")
    redirect_to main_app.root_path
  end

  def user_params
    params.permit(:email, :password)
  end
end
