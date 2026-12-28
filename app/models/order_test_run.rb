# A real order, placed and cancelled again by a test employee, to prove that
# ordering works from end to end. Every step is timed. Once one fails, the
# rest are skipped, and the run says which one it was.
#
# A run is green, or slow when all its steps took longer than SLOW, or red.
class OrderTestRun < ApplicationRecord
  Failed = Class.new(StandardError)
  SLOW = 1000 # milliseconds; a good run takes well under 100

  belongs_to :order, optional: true

  scope :latest_first, -> { order(created_at: :desc) }

  # Parallel runs (as in a load test) each take their own lane, so that no two
  # of them share a test employee and with it a cart.
  def self.perform!(lane: 1)
    new.tap { |run| run.perform(tester(lane)) }.tap(&:save!)
  end

  def self.tester(lane)
    User.create_with(name: "Bestelltest #{lane}", password: SecureRandom.base58(24))
      .find_or_create_by!(email_address: "bestelltest-#{lane}@nordfunk.example")
  end

  def perform(tester)
    product = stock = nil

    step("Gerät auf Lager finden") { product = Product.where(inventory_count: 1..).order(:price).first or raise Failed, "Kein Gerät ist auf Lager" }
    step("In den Warenkorb legen") { stock = product.inventory_count; tester.add_to_cart(product) }
    step("Bestellen") { self.order = tester.check_out(test: true) }
    step("Warenkorb ist leer") { expect tester.cart_items.count, to_be: 0 }
    step("Bestand ist gesunken") { expect product.reload.inventory_count, to_be: stock - 1 }
    step("Stornieren") { order.move_to("cancelled") or raise ActiveRecord::RecordInvalid, order }
    step("Bestand ist zurück") { expect product.reload.inventory_count, to_be: stock }
  end

  def passed? = steps.any? && steps.all? { _1["passed"] }
  def duration = steps.sum { _1["milliseconds"] }

  def state
    if !passed? then "failed"
    elsif duration > SLOW then "slow"
    else "passed"
    end
  end

  def state_name = self.class.human_attribute_name("state.#{state}")

  # The same sentence for the AI and for the Verwaltung.
  def summary
    case state
    when "passed" then "Bestelltest #{id}: grün in #{duration.to_fs(:delimited)} ms."
    when "slow" then "Bestelltest #{id}: langsam, #{duration.to_fs(:delimited)} ms statt höchstens #{SLOW.to_fs(:delimited)} ms."
    else "Bestelltest #{id}: rot nach #{duration.to_fs(:delimited)} ms, beim Schritt „#{steps.last["name"]}“."
    end
  end

  private
    def step(name)
      return if failed?

      started = now
      yield
      record name, started
    rescue => error
      record name, started, error: error.message
    end

    def record(name, started, error: nil)
      steps << { "name" => name, "passed" => error.nil?, "milliseconds" => ((now - started) * 1000).round, "error" => error }.compact
    end

    def failed? = steps.any? { !_1["passed"] }
    def now = Process.clock_gettime(Process::CLOCK_MONOTONIC)

    def expect(actual, to_be:)
      raise Failed, "ist #{actual}, sollte #{to_be} sein" unless actual == to_be
    end
end
