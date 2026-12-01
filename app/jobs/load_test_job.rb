# Fires a load test at the shop: page views in parallel, each in its own thread,
# and orders one after the other as order tests, both at the rate asked for.
class LoadTestJob < ApplicationJob
  PAGES = [ "/", "/products", "/products?category=smartphone", "/products?category=tablet" ]

  def perform(load_test)
    browsing = Thread.new do
      at_rate(load_test.browse_per_second, load_test.seconds) { Thread.new { ShopProbe.visit PAGES.sample } }.map(&:value)
    end
    ordering = at_rate(load_test.orders_per_second, load_test.seconds) { ShopProbe.measure { OrderTestRun.perform!.passed? } }

    load_test.finish! browsing: browsing.value, ordering:
  end

  private
    # Runs the block `rate` times a second for `seconds`, and returns what each run returned.
    def at_rate(rate, seconds)
      started = Process.clock_gettime(Process::CLOCK_MONOTONIC)
      (rate * seconds).times.map do |index|
        sleep [ started + index.fdiv(rate) - Process.clock_gettime(Process::CLOCK_MONOTONIC), 0 ].max
        yield
      end
    end
end
