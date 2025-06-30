class AbonamenteController < ApplicationController
  def index
    @abonamente = Abonamente.all
    @total = Abonamente.sum(:cost)
  end

  def show
    @abonament = Abonamente.find(params[:id])
  end

  def new 
    @abonament = ::Abonamente.new
  end

  def create
    @abonament = Abonamente.new(abonament_params)
    if @abonament.save
      redirect_to @abonament
    else
      render :new, status: :unprocessable_entity 
    end
  end
  private
    def abonament_params
      params.expect(abonament:[:name, :cost])
    end

end
