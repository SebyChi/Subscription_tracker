every 1.day, at: "9:00 am" do
  runner "Subscription.subscription_expiring"
  runner "Subscription.renew_subscription"
  runner "MonthlyExpense.new_month"
end
