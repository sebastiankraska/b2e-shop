require "test_helper"

class OrderTestRunTest < ActiveSupport::TestCase
  include ActionMailer::TestHelper

  test "orders the cheapest device for real and cancels it again" do
    assert_no_difference -> { products(:tshirt).reload.inventory_count } do
      assert_no_enqueued_emails do
        @run = OrderTestRun.perform!
      end
    end

    assert @run.passed?
    assert_equal 7, @run.steps.size
    assert @run.order.test?
    assert @run.order.cancelled?
    assert_equal products(:tshirt), @run.order.items.sole.product
  end

  test "stops at the first step that fails and says which" do
    Product.update_all(inventory_count: 0)
    run = OrderTestRun.perform!

    assert_not run.passed?
    assert_equal [ "Gerät auf Lager finden" ], run.steps.pluck("name")
    assert_equal "Kein Gerät ist auf Lager", run.steps.first["error"]
    assert_match "rot nach", run.summary
  end

  test "a run whose steps all pass, but slowly, is slow, not green" do
    run = OrderTestRun.new(id: 9, steps: [ { "name" => "Bestellen", "passed" => true, "milliseconds" => 2_300 } ])

    assert_equal [ "slow", "Langsam" ], [ run.state, run.state_name ]
    assert_equal "Bestelltest 9: langsam, 2.300 ms statt höchstens 1.000 ms.", run.summary
  end

  test "parallel runs each get a test employee of their own" do
    assert_not_equal OrderTestRun.tester(1), OrderTestRun.tester(2)
    assert_equal OrderTestRun.tester(1), OrderTestRun.tester(1)
  end

  test "test orders stay out of the real ones" do
    run = OrderTestRun.perform!
    assert_not_includes Order.real, run.order
  end
end
