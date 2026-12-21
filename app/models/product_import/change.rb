# A value an import changed on a product: what it was before, and what the import wrote.
# Set against the product as it is now, it shows whether the change still stands.
class ProductImport::Change < ApplicationRecord
  belongs_to :product_import
  belongs_to :product

  def now = product[field]
  def standing? = now == after

  def state
    if standing? then "standing"
    elsif now == before then "undone"
    else "changed_since"
    end
  end

  def state_name = self.class.human_attribute_name("state.#{state}")
  def undo! = product.update!(field => before)
end
