require "test_helper"

class LoadTestJobTest < ActiveJob::TestCase
  test "orders for real at the rate asked for, and counts a shop it cannot reach as errors" do
    load_test = LoadTest.create!(browse_per_second: 2, orders_per_second: 2, seconds: 1)
    LoadTestJob.perform_now(load_test)

    assert_equal({ "count" => 2, "errors" => 0 }, load_test.ordering.slice("count", "errors"))
    assert_equal({ "count" => 2, "errors" => 2 }, load_test.browsing.slice("count", "errors"))
    assert_equal 2, Order.where(test: true).count
  end
end
