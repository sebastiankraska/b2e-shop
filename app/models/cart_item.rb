class CartItem < ApplicationRecord
  belongs_to :user
  belongs_to :product

  attribute :quantity, default: 0
  validates :quantity, numericality: { greater_than: 0 }

  def subtotal = product.price * quantity

  def to_order_item
    OrderItem.new(product: product, quantity: quantity, price: product.price)
  end
end
