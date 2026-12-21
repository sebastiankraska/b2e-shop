class AddTestToOrders < ActiveRecord::Migration[8.1]
  def change
    add_column :orders, :test, :boolean, default: false, null: false
  end
end
