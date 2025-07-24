module UsersHelper
  def admin_fields(form)
    return unless current_user&.admin?

    form.label(:role) +
    form.text_field(:role) +
    form.label(:email_address) +
    form.text_field(:email_address)
   end

   def is_subscription?(version)
    if version.item_type.humanize == "Subscription"
      return Subscription.find_by(id: version.id)&.name || "Removed"
    end

    Item.find_by(id: version.id)&.name || "Removed"
   end

   def log_in_as(user, password: "securepassword")
    post session_path, params: { email_address: user.email_address, password: password }
   end
end
