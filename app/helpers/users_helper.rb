module UsersHelper
  def admin_fields(form)
    return unless current_user&.admin?

    form.label(:role) +
    form.text_field(:role) +
    form.label(:email_address) +
    form.text_field(:email_address)
   end
end
