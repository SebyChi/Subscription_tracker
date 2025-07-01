class SubscriptionMailer < ApplicationMailer
  def is_expiring
    @subscription = params[:subscription]
    mail to: params[:subscriber].email
  end
end
