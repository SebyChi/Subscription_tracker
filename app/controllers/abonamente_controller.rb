class AbonamenteController < ApplicationController
  def index
    @abonamente = Abonamente.all
  end
  def show
    @abonament = Abonamente.find(params[:id])
  end
  def new 
    @abonament = Abonamente.new
  end
  def create
    @product = Product.new(abonament_params)
    if @abonament.save
      redirect_to @abonament
    else
      render :new
  end
  private
    def abonament_params
      param.expect(abonament:[:name, :cost])
    end


end
