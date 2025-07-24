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
  def role_user_params(overrides = {}) {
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
  def valid_subscription_params(overrides = {}) {
      subscription: {
        name: "Netflix update",
        cost: 20,
        category: "entertainment",
        expires_on: Date.today + 30,
        plan_type: "monthly",
        currency: "USD"
      }
    }
  end
  def invalid_subscription_params(overrides = {}) {
      subscription: {
        name: "",
        cost: 20
      }
    }
  end
end
