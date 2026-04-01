class CreateCars < ActiveRecord::Migration[7.1]
  def change
    create_table :cars do |t|
      t.references :user, null: false, foreign_key: true

      # Identité du véhicule
      t.string  :name,             null: false
      t.string  :brand
      t.string  :model
      t.string  :color,            default: "blue"
      t.integer :mileage,          default: 0
      t.date    :purchase_date
      t.date    :production_date

      # Documents & assurance
      t.date    :insurance_expiry
      t.string  :insurance_company

      # Contrôle technique
      t.date    :last_technical_control
      t.date    :next_technical_control

      # Pneus avant
      t.date    :front_tires_changed_at
      t.boolean :front_snow_tires,  default: false

      # Pneus arrière
      t.date    :rear_tires_changed_at
      t.boolean :rear_snow_tires,   default: false

      # Notes libres
      t.text    :notes

      t.timestamps
    end
  end
end
