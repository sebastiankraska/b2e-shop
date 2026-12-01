require "test_helper"

class Orders::CancellationsControllerTest < ActionDispatch::IntegrationTest
  test "an employee cancels an order that is not shipped yet" do
    sign_in_as users(:one)
    post order_cancellation_path(orders(:first))

    assert orders(:first).reload.cancelled?
    assert_redirected_to order_path(orders(:first))
  end

  test "a shipped order can no longer be cancelled" do
    orders(:first).update!(status: "shipped")
    sign_in_as users(:one)
    post order_cancellation_path(orders(:first))

    assert orders(:first).reload.shipped?
    assert_equal "Die Bestellung ist schon „Versendet“, das bleibt so", flash[:alert]
  end

  test "nobody cancels someone else's order" do
    sign_in_as users(:two)
    post order_cancellation_path(orders(:first))

    assert_response :not_found
    assert orders(:first).reload.received?
  end
end
