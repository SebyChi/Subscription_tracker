module ApplicationHelper
  def redirect_to_dashboard
    image = image_tag "dashboard_image.png", alt: t("actions.dashboard"), class: "sidebar-icon"
    link = link_to t("actions.dashboard"), dashboard_path, class: "sidebar-link"
    (image+link).html_safe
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
end
