class CreateProductImports < ActiveRecord::Migration[8.1]
  def change
    create_table :product_imports do |t|
      t.string :status, null: false, default: "running"
      t.integer :line_count, null: false
      t.integer :updated_count, null: false, default: 0
      t.integer :rejected_count, null: false, default: 0
      t.json :rejections, null: false, default: []
      t.datetime :finished_at
      t.timestamps
    end
  end
end
