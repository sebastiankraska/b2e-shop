class CreateShopErrors < ActiveRecord::Migration[8.1]
  def change
    create_table :shop_errors do |t|
      t.string :kind, null: false
      t.text :message, null: false
      t.string :source
      t.timestamps
    end
  end
end
