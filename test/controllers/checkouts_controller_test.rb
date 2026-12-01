require "test_helper"

class CheckoutsControllerTest < ActionDispatch::IntegrationTest
  test "an employee orders what is in the cart" do
    sign_in_as users(:one)

    assert_difference -> { Order.count } do
      post checkout_path
    end
    assert_redirected_to order_path(Order.last)
  end

  test "an empty cart sends the employee back with a reason" do
    sign_in_as users(:two)
    post checkout_path

    assert_redirected_to cart_path
    assert_equal "Warenkorb ist leer", flash[:alert]
  end

  test "guests are sent to the sign-in page" do
    post cart_items_path(product_id: products(:phone))
    assert_redirected_to new_session_path
  end
end
