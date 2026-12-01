class User < ApplicationRecord
  include Demo

  has_secure_password
  has_secure_token :mcp_token
  has_many :sessions, dependent: :destroy
  has_many :cart_items, dependent: :destroy
  has_many :orders

  normalizes :email_address, with: ->(e) { e.strip.downcase }
  validates :name, presence: true

  def add_to_cart(product)
    cart_items.find_or_initialize_by(product: product).increment(:quantity).save!
  end

  # What the administrator orders is always a test: they try the shop, they do not shop.
  def check_out(test: admin?)
    transaction do
      orders.create!(items: cart_items.map(&:to_order_item), test:).tap { cart_items.destroy_all }
    end
  end
end
