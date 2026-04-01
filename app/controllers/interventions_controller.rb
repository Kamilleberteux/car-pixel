class InterventionsController < ApplicationController
  before_action :set_car
  before_action :set_intervention, only: [:edit, :update, :destroy]

  def index
    @interventions = @car.interventions.recent
    @grouped = @interventions.group_by { |i| i.done_at.year }
  end

  def new
    @intervention = @car.interventions.build(done_at: Date.today)
  end

  def create
    @intervention = @car.interventions.build(intervention_params)

    if @intervention.save
      # Mise à jour automatique des dates sur la voiture si pertinent
      sync_car_dates(@intervention)
      redirect_to car_interventions_path(@car), notice: "Intervention enregistrée !"
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit; end

  def update
    if @intervention.update(intervention_params)
      sync_car_dates(@intervention)
      redirect_to car_interventions_path(@car), notice: "Intervention mise à jour."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @intervention.destroy
    redirect_to car_interventions_path(@car), notice: "Intervention supprimée."
  end

  private

  def set_car
    @car = current_user.cars.find(params[:car_id])
  rescue ActiveRecord::RecordNotFound
    redirect_to cars_path, alert: "Véhicule introuvable."
  end

  def set_intervention
    @intervention = @car.interventions.find(params[:id])
  end

  def intervention_params
    params.require(:intervention).permit(
      :title, :category, :done_at, :mileage_at, :cost, :notes
    )
  end

  # Synchronise automatiquement les champs de la voiture après une intervention
  def sync_car_dates(intervention)
    case intervention.category
    when "tires_front"
      @car.update_column(:front_tires_changed_at, intervention.done_at)
    when "tires_rear"
      @car.update_column(:rear_tires_changed_at, intervention.done_at)
    when "technical_control"
      @car.update_columns(
        last_technical_control: intervention.done_at,
        next_technical_control: intervention.done_at + 2.years
      )
    when "insurance"
      @car.update_column(:insurance_expiry, intervention.done_at + 1.year)
    end
  end
end
