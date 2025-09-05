module UsersHelper
  def user_timezones
  [
    [ "UTC (Universal Time Coordinated)", "UTC" ],
    [ "Eastern Time (US & Canada)", "Eastern Time (US & Canada)" ],
    [ "Central Time (US & Canada)", "Central Time (US & Canada)" ],
    [ "Mountain Time (US & Canada)", "Mountain Time (US & Canada)" ],
    [ "Pacific Time (US & Canada)", "Pacific Time (US & Canada)" ],
    [ "London (GMT)", "London" ],
    [ "Berlin (Central European Time)", "Berlin" ],
    [ "Bucharest (Eastern European Time)", "Bucharest" ],
    [ "Istanbul (Turkey)", "Istanbul" ],
    [ "Moscow", "Moscow" ],
    [ "Dubai", "Abu Dhabi" ],
    [ "India (IST)", "Chennai" ],
    [ "Bangkok", "Bangkok" ],
    [ "Hong Kong", "Hong Kong" ],
    [ "Tokyo", "Tokyo" ],
    [ "Sydney", "Sydney" ]
  ]
  end

  def user_languages
    [
      [ "English", "en" ],
      [ "Romanian", "ro" ]
    ]
  end
  def admin_fields(form)
    return unless current_user&.admin?

    form.label(:role) +
    form.select(:role, options_for_select([ [ "Admin", "admin" ], [ "Contributor", "contributor" ], [ "Viewer", "viewer" ] ])) +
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
