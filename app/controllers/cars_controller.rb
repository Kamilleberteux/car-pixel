class CarsController < ApplicationController
  before_action :set_car, only: [:show, :edit, :update, :destroy]

  def index
    @cars = current_user.cars.order(:name)
  end

  def show
    @alerts   = @car.upcoming_alerts
    @interventions = @car.interventions.recent.limit(5)
  end

  def new
    @car = current_user.cars.build
  end

  def create
    @car = current_user.cars.build(car_params)

    if @car.save
      redirect_to @car, notice: "Véhicule ajouté !"
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit; end

  def update
    if @car.update(car_params)
      redirect_to @car, notice: "Véhicule mis à jour."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @car.destroy
    redirect_to cars_path, notice: "Véhicule supprimé."
  end

  private

  def set_car
    @car = current_user.cars.find(params[:id])
  rescue ActiveRecord::RecordNotFound
    redirect_to cars_path, alert: "Véhicule introuvable."
  end

  def car_params
    params.require(:car).permit(
      :name, :brand, :model, :color, :mileage,
      :purchase_date, :production_date,
      :insurance_expiry, :insurance_company,
      :last_technical_control, :next_technical_control,
      :front_tires_changed_at, :front_snow_tires,
      :rear_tires_changed_at, :rear_snow_tires,
      :notes
    )
  end
end
