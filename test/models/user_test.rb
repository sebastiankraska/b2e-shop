require "test_helper"

class UserTest < ActiveSupport::TestCase
  include ActionMailer::TestHelper

  test "downcases and strips email_address" do
    user = User.new(email_address: " DOWNCASED@EXAMPLE.COM ")
    assert_equal("downcased@example.com", user.email_address)
  end

  test "adding a product twice raises the quantity" do
    user = users(:one)

    assert_no_difference -> { user.cart_items.count } do
      user.add_to_cart products(:phone)
    end
    assert_equal 2, user.cart_items.find_by(product: products(:phone)).quantity
  end

  test "checking out turns the cart into an order and takes the items from stock" do
    user = users(:one)

    order = nil
    assert_enqueued_emails(1) { order = user.check_out }

    assert_equal [ [ products(:phone), 1, 449 ] ], order.items.map { [ _1.product, _1.quantity, _1.price ] }
    assert order.received?
    assert_empty user.cart_items
    assert_equal 1, products(:phone).reload.inventory_count
  end

  test "checking out more than is in stock changes nothing" do
    user = users(:one)
    user.cart_items.first.update!(quantity: 3)

    error = assert_raises(ActiveRecord::RecordInvalid) { user.check_out }

    assert_equal "Fairphone 6: nur noch 2 auf Lager", error.record.errors.full_messages.to_sentence
    assert_equal 1, user.cart_items.count
    assert_equal 2, products(:phone).reload.inventory_count
  end

  test "an empty cart cannot be checked out" do
    error = assert_raises(ActiveRecord::RecordInvalid) { users(:two).check_out }
    assert_equal "Warenkorb ist leer", error.record.errors.full_messages.to_sentence
  end

  test "what the administrator orders is a test order" do
    users(:admin).add_to_cart(products(:tshirt))
    assert users(:admin).check_out.test?
  end
end
