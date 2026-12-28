class Order < ApplicationRecord
  belongs_to :user
  has_many :items, class_name: "OrderItem", dependent: :destroy

  enum :status, { received: "received", shipped: "shipped", cancelled: "cancelled" }, validate: true

  validates :items, presence: true
  validate :items_in_stock, on: :create
  validate :status_final_once_shipped_or_cancelled, on: :update, if: :status_changed?

  # Test orders come from the order test (OrderTestRun). They are real, but nobody
  # gets a mail for them, and the Verwaltung only shows them when asked to.
  scope :real, -> { where(test: false) }

  after_create_commit -> { OrderMailer.with(order: self).received.deliver_later }, unless: :test?
  after_update :restock, if: -> { saved_change_to_status?(to: "cancelled") }

  def total = items.sum(&:subtotal)
  def cancellable? = received?

  # Changes the status on the order as it is now, not as this request loaded it. Of two
  # cancellations at the same moment, the second waits and then finds it cancelled.
  def move_to(status) = with_lock { update(status:) }

  private
    def items_in_stock
      items.reject(&:in_stock?).each do |item|
        errors.add :base, "#{item.product.name}: nur noch #{item.product.inventory_count} auf Lager"
      end
    end

    # Only a received order moves on, to shipped or cancelled; after that its status stays.
    def status_final_once_shipped_or_cancelled
      unless status_was == "received"
        errors.add :base, "Die Bestellung ist schon „#{self.class.human_attribute_name("status.#{status_was}")}“, das bleibt so"
      end
    end

    # Always in the same order, so that two cancellations never wait for each other.
    def restock
      items.sort_by(&:product_id).each(&:restock)
    end
end
