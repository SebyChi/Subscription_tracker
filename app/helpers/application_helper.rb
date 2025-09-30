module ApplicationHelper
  def redirect_to_dashboard
    image = image_tag "dashboard_image.png", alt: t("actions.dashboard"), class: "sidebar-icon"
    link = link_to t("actions.dashboard"), dashboard_path, class: "sidebar-link"
    (image+link).html_safe
  end

  def history_page?
    if request.path.include?("history")
      redirect_to_dashboard
    else
      image = image_tag "history_image.png", alt: t("titles.history"), class: "sidebar-icon"
      link = link_to t("titles.history"), history_path, class: "sidebar-link"
      (image+link).html_safe
    end
  end

  def settings_page?
      if request.path.include?("settings")
        redirect_to_dashboard
      else
        image = image_tag "settings_image.png", alt: t("actions.settings"), class: "sidebar-icon"
        link = link_to t("actions.settings"), settings_path, class: "sidebar-link"
        (image+link).html_safe
      end
  end

  def subscriptions_page?
    if request.path.include?("subscriptions")
      redirect_to_dashboard
    else
      image = image_tag "subscription_image.png", alt: "Subscriptions", class: "sidebar-icon"
      link = link_to t("subscriptions.name"), subscriptions_path, class: "sidebar-link"
      (image+link).html_safe
    end
  end

  def items_page?
    if request.path.include?("items")
      redirect_to_dashboard
    else
      image = image_tag "items_image.png", alt: "Items", class: "sidebar-icon"
      link = link_to t("items.name"), items_path, class: "sidebar-link"
      (image+link).html_safe
    end
  end

  def users_page?
    if request.path.include?("user_management")
      redirect_to_dashboard
    else
      image = image_tag "users_image.png", alt: "Users", class: "sidebar-icon"
      link = link_to t("actions.manage_users"), user_management_path, class: "sidebar-link"
      (image+link).html_safe
    end
  end

  def logout
    image = image_tag "logout_image.png", alt: "Logout", class: "sidebar-icon"
    link = button_to t("auth.logout"), destroy_session_path, method: :delete, data: { confirm: "Are you sure?" }, class: "sidebar-link bg-[var(--secondary-bg)]! hover:bg-[var(--highlight)]!"
    (image+link).html_safe
  end

  def breadcrumb_items
    base = [ { name: "Dashboard", path: dashboard_path } ]
    case controller_name
    when "items"
      base<<{ name: "Items", path: items_path }
      case action_name
      when "show"
        base<<{ name: @item.name, path: item_path(@item) }
      when "audit"
        base<<{ name: @item.name, path: item_path(@item) }
        base<<{ name: "Audit", path: audit_item_path(@item) }
      end
    when "subscriptions"
      base<<{ name: "Subscriptions", path: subscriptions_path }
      case action_name
      when "show"
        base<<{ name: @subscription.name, path: subscription_path(@subscription) }
      when "audit"
        base<<{ name: @subscription.name, path: subscription_path(@subscription) }
        base<<{ name: "Audit", path: audit_subscription_path(@subscription) }
      when "new"
        base<<{ name: "New subscription", path: new_subscription_path }
      when "edit"
        base<<{ name: @subscription.name, path: subscription_path(@subscription) }
        base<<{ name: "Edit", path: edit_subscription_path(@subscription) }
      when "advanced_edit"
        base<<{ name: @subscription.name, path: subscription_path(@subscription) }
        base<<{ name: "Edit", path: edit_subscription_path(@subscription) }
        base<<{ name: "Advanced Edit", path: advanced_edit_subscription_path(@subscription) }
      end
    when "dashboard"
      case action_name
      when "settings"
        base<<{ name: "Settings", path: settings_path }
      when "management"
        base<<{ name: "User management", path: user_management_path }
      when "history_management"
        base<<{ name: "Price history", path: history_path }
      end
    when "users"
      case action_name
      when "show"
        base<<{ name: "User management", path: user_management_path }
        base<<{ name: @user.user_name, path: user_path(@user) }
      when "edit"
        if current_user.admin?
          base<<{ name: "User management", path: user_management_path }
          base<<{ name: @user.user_name, path: user_path(@user) }
          base<<{ name: "Edit", path: edit_user_path(@user) }
        else
          base<<{ name: "Settings", path: settings_path }
          base<<{ name: "Edit", path: edit_user_path(@user) }
        end
      end
    when "price_histories"
      case action_name
      when "index"
        base<<{ name: "Price history", path: history_path }
        base<<{ name: @subscription.name, path: subscription_price_histories_path(@subscription) }
      end
    when "expenses"
      case action_name
      when "index"
        base<<{ name: "Price history", path: history_path }
        base<<{ name: @month.month_name, path: monthly_expense_expenses_path(@month) }
      end
    end
    base
  end
end
