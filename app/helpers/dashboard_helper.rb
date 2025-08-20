module DashboardHelper
  def change
    first = MonthlyExpense.last&.total_paid.to_f
    second = MonthlyExpense.last(2).first&.total_paid.to_f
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
end
