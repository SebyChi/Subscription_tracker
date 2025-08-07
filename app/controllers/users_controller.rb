class UsersController < ApplicationController
  skip_before_action :require_authentication, only: [ :new, :create ]
  before_action :set_user, only: [ :destroy, :update, :edit, :show ]

  def preference_update
    @currency = current_user.preferred_currency
    if current_user.update(preferred_currency: params[:user][:preferred_currency])
      update_price_ranges
    end
    current_user.update(preferred_timezone: params[:user][:preferred_timezone])
    current_user.update(preferred_language: params[:user][:preferred_language])
    redirect_back(fallback_location: root_path)
  end

  def create
    @user = User.new(user_params)
    if @user.save
      session[:user_id]=@user.id
      redirect_to dashboard_path
    else
      render :new, status: :unprocessable_entity
    end
  end

  def show
    @versions = PaperTrail::Version.where(whodunnit: @user.email_address).order("created_at DESC")
  end

  def edit
  end

  def new
    @user = User.new
  end

  def update
    if @user.update(user_params)
      redirect_to after_update_path, notice: "Update succesfull"
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    if @user == current_user
      @user.destroy
      redirect_to main_path
    else
      @user.destroy
      head :no_content
    end
  end

  private

  def user_params
    accepted_params = [ :email_address, :password, :user_name, :preferred_currency, :preferred_timezone, :preferred_language ]
    accepted_params << :role if current_user&.admin?
    params.require(:user).permit(accepted_params)
  end

  def after_update_path
    return user_management_path if current_user.admin?

    settings_path
  end

  def set_user
    @user = User.find(params[:id])
  end

  def update_price_ranges
    Subscription.find_each do |sub|
      new_cost = CurrencyConverter.convert(sub.cost, sub.currency, current_user.preferred_currency)
      sub.update_column(:base_cost, new_cost)
    end
    Item.find_each do |item|
      new_cost = CurrencyConverter.convert(item.value, "RON", current_user.preferred_currency)
      item.update_column(:base_cost, new_cost)
    end
    MonthlyExpense.find_each do |month|
      new_cost = CurrencyConverter.convert(month.total_paid, @currency, current_user.preferred_currency)
      month.update_column(:total_paid, new_cost)
    end
  end
end
