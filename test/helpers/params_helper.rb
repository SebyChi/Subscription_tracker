module ParamsHelper
  def valid_user_params(overrides = {}) {
    user: {
      user_name: "Seby",
      email_address: "seby@gmail.com",
      password: "securepassword",
      password_confirmation: "securepassword",
      preferred_currency: "USD"
    }.merge(overrides)
  }
  end
  def invalid_user_params(overrides = {}) {
    user: {
      email_address: "123",
      password: "securepassword",
      user_name: "Seby"
    }.merge(overrides)
  }
  end
  def  role_user_params(overrides = {}) {
    user: {
      user_name: "Seby",
      email_address: "seby@gmail.com",
      password: "securepassword",
      password_confirmation: "securepassword",
      preferred_currency: "USD",
      role: "admin"
    }.merge(overrides)
  }
end
end
