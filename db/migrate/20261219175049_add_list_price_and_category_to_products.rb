class AddListPriceAndCategoryToProducts < ActiveRecord::Migration[8.1]
  def change
    add_column :products, :list_price, :decimal, precision: 10, scale: 2
    add_column :products, :category, :string, default: "smartphone", null: false
  end
end
