class CreateOrderTestRuns < ActiveRecord::Migration[8.1]
  def change
    create_table :order_test_runs do |t|
      t.references :order, foreign_key: true
      t.json :steps, null: false, default: []
      t.timestamps
    end
  end
end
