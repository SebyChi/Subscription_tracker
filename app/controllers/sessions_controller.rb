class SessionsController < ApplicationController
    skip_before_action :require_authentication, only: [ :new, :create ]
    before_action :redirect_if_authenticated, only: [ :create, :new ]
    rate_limit to: 10, within: 3.minutes, only: :create, with: -> { redirect_to new_session_url, alert: "Try again later." }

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
      redirect_to main_path
    end

    def redirect_if_authenticated
      return unless authenticated?

      flash[:alert] = t("auth.session.already_signed_in")
      redirect_to main_app.root_path
    end

    def user_params
      params.permit(:email_address, :password)
    end
end
