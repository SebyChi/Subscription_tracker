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
      icon = <<-HTML
        <svg xmlns="http://www.w3.org/2000/svg" class="h-6 w-6 text-red-400 mr-1" fill="none" viewBox="0 0 24 24" stroke="currentColor">
          <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M7 11l5-5m0 0l5 5m-5-5v12" />
        </svg>
      HTML
      color = "text-red-400"
    else
      icon = <<-HTML
        <svg xmlns="http://www.w3.org/2000/svg" class="h-6 w-6 text-green-400 mr-1" fill="none" viewBox="0 0 24 24" stroke="currentColor">
          <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M17 13l-5 5m0 0l-5-5m5 5V6" />
        </svg>
      HTML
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
      icon = <<-HTML
        <svg xmlns="http://www.w3.org/2000/svg" class="h-6 w-6 text-red-400 mr-1" fill="none" viewBox="0 0 24 24" stroke="currentColor">
          <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M7 11l5-5m0 0l5 5m-5-5v12" />
        </svg>
        HTML
        color = "text-red-400"
    else
      icon = <<-HTML
        <svg xmlns="http://www.w3.org/2000/svg" class="h-6 w-6 text-green-400 mr-1" fill="none" viewBox="0 0 24 24" stroke="currentColor">
          <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M17 13l-5 5m0 0l-5-5m5 5V6" />
        </svg>
      HTML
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
