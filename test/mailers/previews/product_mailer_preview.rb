# Preview all emails at http://localhost:3000/rails/mailers/product_mailer
class ProductMailerPreview < ActionMailer::Preview
  # Preview this email at http://localhost:3000/rails/mailers/product_mailer/in_stock
  def in_stock
    product = Product.first
    ProductMailer.with(product: product, subscriber: product.subscribers.first || Subscriber.new(product: product, email: "preview@example.org")).in_stock
  end
end
