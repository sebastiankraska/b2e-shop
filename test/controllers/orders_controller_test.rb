require "test_helper"

class OrdersControllerTest < ActionDispatch::IntegrationTest
  test "the cancel button says it is working while the request runs, so nobody clicks twice" do
    sign_in_as users(:one)
    get order_path(orders(:first))

    assert_select "form[action=?] button[data-turbo-submits-with]", order_cancellation_path(orders(:first))
  end
end
