class CreateMetricSnapshots < ActiveRecord::Migration[7.2]
  def change
    create_table :metric_snapshots do |t|
      t.references :device, null: false, foreign_key: true
      t.float :cpu_percent
      t.float :memory_percent
      t.float :disk_percent
      t.datetime :recorded_at

      t.timestamps
    end
  end
end
