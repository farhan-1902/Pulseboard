class CreateAlerts < ActiveRecord::Migration[7.2]
  def change
    create_table :alerts do |t|
      t.references :device, null: false, foreign_key: true
      t.string :metric_type
      t.float :value
      t.float :threshold
      t.datetime :triggered_at

      t.timestamps
    end
  end
end
