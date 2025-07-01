class ItemController < ApplicationController
  before_action :set_item, only: %i[ show edit update destroy ]
  allow_unauthenticated_access only: %i[ index show ]
  def index
    @item = Item.all
    @sum = Item.sum()
  end

  def show
  end

  def new
    @item = Item.new
  end

  def create
    @item = Item.new(item_params)
    if @item.save
      redirect_to @item
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @item.update(item_params)
      redirect_to @item
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @item.destroy
    redirect_to item_path
  end

  private

    def set_item
      @item = Item.find(params[:id])
    end
    def item_params
      params.require(:item).permit(:name, :value, :amount)
    end
end
