class CreateLoadTests < ActiveRecord::Migration[8.1]
  def change
    create_table :load_tests do |t|
      t.integer :browse_per_second, null: false
      t.integer :orders_per_second, null: false
      t.integer :seconds, null: false
      t.json :browsing
      t.json :ordering
      t.datetime :finished_at
      t.timestamps
    end
  end
end
