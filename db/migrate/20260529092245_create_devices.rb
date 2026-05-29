class CreateDevices < ActiveRecord::Migration[7.2]
  def change
    create_table :devices do |t|
      t.string :name
      t.string :hostname
      t.string :api_key
      t.string :status

      t.timestamps
    end
  end
end
