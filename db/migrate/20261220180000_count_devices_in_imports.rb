# How many different devices an import's lines name. A file of a million lines
# that names thirteen devices repeats itself.
class CountDevicesInImports < ActiveRecord::Migration[8.1]
  def change
    add_column :product_imports, :device_count, :integer, default: 0, null: false
  end
end
