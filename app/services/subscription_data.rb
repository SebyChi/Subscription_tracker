class SubscriptionData
  def self.build
    Expense.includes(:monthly_expense)
           .group_by(&:category)
           .map do |category, expenses|
      monthly_totals = expenses.group_by { |e| e.paid_on.beginning_of_month }
                               .transform_values { |entries| entries.sum(&:cost) }

      {
        name: category.humanize,
        data: monthly_totals.sort.to_h
      }
    end
  end
end
