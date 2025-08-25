module DashboardHelper
  def change
    first = MonthlyExpense.find_by(month_name: Date.today.strftime("%B %Y"))&.total_paid.to_f
    second = MonthlyExpense.find_by(month_name: (Date.today-1.month).strftime("%B %Y"))&.total_paid.to_f
    (first - second).round(2)
  end

  def percent_change
    expense = MonthlyExpense.last&.total_paid.to_f
    change/expense*100
  end

  def arrow_type
    if percent_change.positive?
      icon = lucide_icon "arrow-up", class: "h-6 w-6 mr-1 text-red-400"
      color = "text-red-400"
    else
      icon = lucide_icon "arrow-down", class: "h-6 w-6 mr-1 text-green-400"
      color = "text-green-400"
    end

    percent = sprintf("%.2f", percent_change.abs)

    raw <<-HTML
      <div class="flex items-center mb-2">
        #{icon}
        <span class="#{color} text-2xl font-bold">#{percent}%</span>
      </div>
    HTML
  end

  def change_det
    if change.positive?
      icon = lucide_icon "arrow-up", class: "h-6 w-6 mr-1 text-red-400"
      color = "text-red-400"
    else
      icon = lucide_icon "arrow-down", class: "h-6 w-6 mr-1 text-green-400"
      color = "text-green-400"
    end

    value = (change.abs).round(2)
    raw <<-HTML
      <div class="flex items-center mb-2">
        #{icon}
        <span class="#{color} text-xl font-bold">#{value}</span>
      </div>
    HTML
  end

  def variable_subscriptions
    awaiting_value&.count || 0
  end

  def updated_cost?(subscription)
    subscription.updated_at > Date.today.beginning_of_day
  end

  def maybe_renew_subscription(subscription)
    subscription.renew if updated_cost?(subscription)
  end

  def awaiting_value
    Subscription.where("expires_on <= ? AND typology = ?", Date.today, "variable")
  end

  def index_reset(index)
    index >= awaiting_value.count
  end
end
