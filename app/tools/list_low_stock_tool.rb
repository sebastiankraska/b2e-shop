class ListLowStockTool < ApplicationTool
  tool_name "list_low_stock"
  description "Geräte, von denen höchstens #{Product::LOW_STOCK} auf Lager sind."
  read_only

  def self.call
    products = Product.with_attached_images.low_stock.order(:inventory_count, :name)

    text = products.map { "#{_1.id}: #{_1.name}, #{_1.inventory_count} auf Lager" }.join("\n")
    reply text.presence || "Von allen Geräten ist genug da.", { products: products.map { product_data _1 } }
  end
end
