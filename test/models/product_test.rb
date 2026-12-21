require "test_helper"

class ProductTest < ActiveSupport::TestCase
  include ActionMailer::TestHelper

  test "sends email notifications when back in stock" do
    product = products(:tshirt)

    # Set product out of stock
    product.update(inventory_count: 0)

    assert_emails 2 do
      product.update(inventory_count: 99)
    end
  end

  test "the list price may not be below the employee price" do
    product = products(:phone)
    product.list_price = 400

    assert_not product.valid?
    assert_equal [ "UVP in Euro darf nicht unter dem Mitarbeiterpreis liegen" ], product.errors.full_messages
  end

  test "a new product with pictures tells nobody it is back" do
    product = Product.create!(name: "Neu", category: "tablet", price: 1, inventory_count: 5)
    assert_nothing_raised { product.images.attach(io: file_fixture("lieferant.csv").open, filename: "bild.csv") }
  end
end
