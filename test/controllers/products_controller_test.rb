require "test_helper"

class ProductsControllerTest < ActionDispatch::IntegrationTest
  test "guests see products and prices but are asked to sign in to order" do
    get product_path(products(:phone))

    assert_response :success
    assert_select "h1", "Fairphone 6"
    assert_select ".price", "449,00 €"
    assert_select "a", "Melde dich an"
  end

  test "only the admin may change products" do
    sign_in_as users(:one)
    patch product_path(products(:phone)), params: { product: { price: 1 } }
    assert_redirected_to root_path
    assert_equal 449, products(:phone).reload.price

    sign_in_as users(:admin)
    patch product_path(products(:phone)), params: { product: { price: 399 } }
    assert_equal 399, products(:phone).reload.price
  end

  test "in the demo the form shows but saves nothing" do
    Rails.configuration.x.demo_logins = true
    sign_in_as users(:admin)

    get new_product_path
    assert_select ".toast.alert", /Aus Sicherheitsgründen gesperrt/
    assert_select "input[type=submit][disabled]"

    assert_no_difference -> { Product.count } do
      post products_path, params: { product: { name: "Quatsch", category: "smartphone", price: 1 } }
    end
    patch product_path(products(:phone)), params: { product: { price: 1 } }
    assert_equal 449, products(:phone).reload.price
    assert_no_difference -> { Product.count } do
      delete product_path(products(:phone))
    end
    assert_redirected_to products_path
  ensure
    Rails.configuration.x.demo_logins = false
  end

  test "saving the form without new pictures keeps the old ones" do
    sign_in_as users(:admin)
    get edit_product_path(products(:phone))

    # An empty hidden field here would post "images: [""]" and remove every picture.
    assert_select "input[type=file][name='product[images][]']"
    assert_select "input[type=hidden][name='product[images][]']", 0
  end

  test "a product that was ordered cannot be deleted" do
    sign_in_as users(:admin)

    assert_no_difference -> { Product.count } do
      delete product_path(products(:tshirt))
    end
    assert_redirected_to product_path(products(:tshirt))
  end

  test "the catalog filters by category and search word" do
    get products_path(category: "smartphone", query: "fair")
    assert_equal [ "Fairphone 6" ], css_select(".card h3").map(&:text)

    get products_path(query: "nothing like this")
    assert_select ".card", 0
  end
end
