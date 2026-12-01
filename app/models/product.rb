class Product < ApplicationRecord
  include Notifications

  LOW_STOCK = 3

  has_many :cart_items, dependent: :destroy
  has_many :order_items, dependent: :restrict_with_error
  has_rich_text :description
  has_many_attached :images do |image|
    image.variant :card, resize_to_limit: [ 480, 360 ], preprocessed: true
    image.variant :large, resize_to_limit: [ 1280, 960 ], preprocessed: true
  end

  enum :category, { smartphone: "smartphone", tablet: "tablet" }, validate: true

  validates :name, presence: true
  validates :price, numericality: { greater_than_or_equal_to: 0 }
  validates :list_price, numericality: { greater_than_or_equal_to: :price }, allow_nil: true
  validates :inventory_count, numericality: { greater_than_or_equal_to: 0 }

  scope :search, ->(query) { where("name LIKE ?", "%#{sanitize_sql_like(query)}%") if query.present? }
  scope :in_category, ->(category) { where(category: category) if category.present? }
  scope :low_stock, -> { where(inventory_count: ..LOW_STOCK) }

  def savings = list_price - price
  def low_stock? = inventory_count <= LOW_STOCK
end
