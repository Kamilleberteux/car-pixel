class CreateInterventions < ActiveRecord::Migration[7.1]
  def change
    create_table :interventions do |t|
      t.references :car, null: false, foreign_key: true

      t.string  :title,       null: false
      t.string  :category,    null: false  # oil, tires, brakes, technical_control, insurance, other
      t.date    :done_at,     null: false
      t.integer :mileage_at
      t.decimal :cost,        precision: 8, scale: 2
      t.text    :notes

      t.timestamps
    end

    add_index :interventions, [:car_id, :done_at]
  end
end
