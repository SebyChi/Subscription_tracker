class SubscriptionMailer < ApplicationMailer
  include Rails.application.routes.url_helpers

  def is_expiring
    @subscription = params[:subscription]
    @user = params[:user]
    mail to: params[:user].email_address
  end
  def renew_price
    @subscription = params[:subscription]
    @user = params[:user]
    mail to: params[:user].email_address
  end
end
