class ItemsController < ApplicationController
  before_action :set_item, only: %i[ show edit update destroy audit ]

  def index
    @items = Item.all
    @sum = Item.sum(:base_cost).round(2)
    @q = Item.ransack(params[:q])
    @items = @q.result(distinct: true).order(:name)
    @categories = Item.distinct.pluck(:category).compact

    if params[:category].present? && params[:category] != "All Categories"
      @items = @items.where(category: params[:category])
    end
  end

  def show
  end

  def new
    @item = Item.new
  end

  def audit
  end

  def create
    @item = Item.new(item_params)
    @item.base_cost = Item.calculate_base_cost(current_user.preferred_currency, @item)
    if @item.save
      redirect_to @item
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    @item.assign_attributes(item_params)
    @item.base_cost = Item.calculate_base_cost(current_user.preferred_currency, @item)

    if @item.save
      redirect_to @item
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @item.destroy
    redirect_to items_path
  end

  private

  def set_item
    @item = Item.find(params[:id])
  end

  def item_params
    params.require(:item).permit(:name, :value, :serial_number, :category, :purchased_on)
  end
end
