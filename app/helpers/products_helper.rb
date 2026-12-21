module ProductsHelper
  # A photo if the admin uploaded one, otherwise a drawing of the category.
  def product_image(product, variant: :card)
    if product.images.attached?
      image_tag product.images.first.variant(variant), alt: product.name
    else
      image_tag "#{product.category}.svg", alt: product.name
    end
  end

  # 569.0 as "569.00" for a number field, which wants a dot and no thousands separator.
  def plain_amount(amount)
    format("%.2f", amount) if amount
  end
end
