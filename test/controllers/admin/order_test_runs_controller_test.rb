require "test_helper"

class Admin::OrderTestRunsControllerTest < ActionDispatch::IntegrationTest
  setup { sign_in_as users(:admin) }

  test "the Verwaltung starts an order test and sees what the AI sees" do
    post admin_order_test_runs_path
    run = OrderTestRun.last
    assert_equal run.summary, flash[:notice]

    get admin_order_test_runs_path
    assert_select ".test-run", /Bestelltest #{run.id}.*#{run.duration} ms/m
    assert_select ".test-steps li.passed", 7
  end

  test "test orders are hidden until asked for" do
    order = OrderTestRun.perform!.order

    get admin_orders_path
    assert_select "h2", text: /Bestellung #{order.id}\b/, count: 0
    assert_select ".tabs a", "Nur Test (1)"

    get admin_orders_path(kind: "test")
    assert_select "h2", /Bestellung #{order.id}\s+Test/
  end

  test "employees cannot run order tests" do
    sign_in_as users(:one)
    post admin_order_test_runs_path
    assert_redirected_to root_path
  end
end
