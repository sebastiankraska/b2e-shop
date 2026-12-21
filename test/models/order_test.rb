require "test_helper"

class OrderTest < ActiveSupport::TestCase
  test "total adds up the items at the price paid" do
    assert_equal 30, orders(:first).total
  end

  test "unknown status is rejected" do
    assert_not orders(:first).update(status: "lost")
  end

  test "cancelling puts the items back in stock" do
    assert_difference -> { products(:tshirt).reload.inventory_count }, +2 do
      orders(:first).update!(status: "cancelled")
    end
  end

  test "shipping leaves the stock alone" do
    assert_no_difference -> { products(:tshirt).reload.inventory_count } do
      orders(:first).update!(status: "shipped")
    end
  end

  test "a shipped order cannot be cancelled" do
    order = orders(:first)
    order.update!(status: "shipped")

    assert_not order.update(status: "cancelled")
    assert_equal [ "Die Bestellung ist schon „Versendet“, das bleibt so" ], order.errors.full_messages
  end

  test "a cancelled order stays cancelled" do
    order = orders(:first)
    order.update!(status: "cancelled")

    assert_no_difference -> { products(:tshirt).reload.inventory_count } do
      assert_not order.update(status: "received")
    end
  end
end
