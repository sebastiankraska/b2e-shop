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
  #
  # The lock on the employee keeps a double click from ordering the same cart twice, the one on
  # the devices keeps two employees from buying the last one. Both read again what they lock.
  def check_out(test: admin?)
    with_lock do
      Product.lock.order(:id).find(cart_items.pluck(:product_id))
      orders.create!(items: cart_items.map(&:to_order_item), test:).tap { cart_items.destroy_all }
    end
  end
end
