require "test_helper"

class Admin::OrdersControllerTest < ActionDispatch::IntegrationTest
  test "the admin sets the status" do
    sign_in_as users(:admin)
    patch admin_order_path(orders(:first)), params: { order: { status: "shipped" } }

    assert orders(:first).reload.shipped?
  end

  test "the admin sees an order as its employee does, with who ordered it" do
    sign_in_as users(:admin)
    get admin_order_path(orders(:first))

    assert_select "h1", "Bestellung #{orders(:first).id}"
    assert_select "p.muted", /Von Jana Peters/
    assert_select ".lines.receipt li", orders(:first).items.count
    assert_select ".order-actions button", "Versenden"
  end

  test "cancelling says the stock is back" do
    sign_in_as users(:admin)
    patch admin_order_path(orders(:first)), params: { order: { status: "cancelled" } }

    assert_equal "Bestellung #{orders(:first).id} ist storniert, der Bestand ist zurückgebucht.", flash[:notice]
  end

  test "a final status is not changed and the admin hears why" do
    sign_in_as users(:admin)
    orders(:first).update!(status: "shipped")
    patch admin_order_path(orders(:first)), params: { order: { status: "cancelled" } }

    assert orders(:first).reload.shipped?
    assert_equal "Die Bestellung ist schon „Versendet“, das bleibt so", flash[:alert]
  end

  test "the admin sees the stock, the scarcest first" do
    sign_in_as users(:admin)
    get admin_inventory_path

    assert_response :success
    assert_select ".stock-list li:first-child", /Fairphone 6.*Knapp/m
  end

  test "employees cannot see the admin area" do
    sign_in_as users(:one)

    get admin_orders_path
    assert_redirected_to root_path

    get admin_inventory_path
    assert_redirected_to root_path
  end

  test "employees only see their own orders" do
    sign_in_as users(:two)
    get order_path(orders(:first))

    assert_response :not_found
  end
end
