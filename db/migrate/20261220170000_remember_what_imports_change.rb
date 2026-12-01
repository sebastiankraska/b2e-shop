# Imports skip rows that change nothing, and remember every value they change: what it
# was before and what they wrote. That shows what an import did, whether it still stands,
# and lets it be undone without touching what others changed since.
class RememberWhatImportsChange < ActiveRecord::Migration[8.1]
  def change
    add_column :product_imports, :unchanged_count, :integer, default: 0, null: false

    create_table :product_import_changes do |t|
      t.references :product_import, null: false, foreign_key: true, index: false
      t.references :product, null: false, foreign_key: true
      t.string :field, null: false
      t.decimal :before, precision: 10, scale: 2
      t.decimal :after, precision: 10, scale: 2
      t.timestamps
      t.index %i[ product_import_id product_id field ], unique: true, name: "index_product_import_changes"
    end
  end
end
