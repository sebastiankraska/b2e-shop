class OrderItem < ApplicationRecord
  belongs_to :order
  belongs_to :product

  after_create { product.decrement!(:inventory_count, quantity) }

  def in_stock? = quantity <= product.inventory_count
  def subtotal = price * quantity

  # Puts the items back on the shelf. Saving the product, rather than incrementing the column,
  # runs its callbacks, so whoever waits for it hears when it is back in stock.
  def restock
    product.with_lock { product.update!(inventory_count: product.inventory_count + quantity) }
  end
end
