# A short load test against the shop itself: page views and real (test) orders
# at a set rate, for a few seconds. LoadTestJob fires them; this keeps the
# settings, their limits and what came out: how many, p50, p95 and errors.
class LoadTest < ApplicationRecord
  LIMITS = { browse_per_second: 100, orders_per_second: 10, seconds: 60 }

  # Measured in production mode: up to about 60 page views a second stay fast. "Groß" stays
  # below that; the limits above leave the agent room to find where the shop gives way.
  PRESETS = {
    "Klein" => { browse_per_second: 10, orders_per_second: 1, seconds: 10 },
    "Mittel" => { browse_per_second: 30, orders_per_second: 3, seconds: 20 },
    "Groß" => { browse_per_second: 50, orders_per_second: 5, seconds: 30 }
  }

  validates :browse_per_second, :orders_per_second, numericality: { only_integer: true, greater_than_or_equal_to: 0 }
  validates :seconds, numericality: { only_integer: true, greater_than: 0 }
  validate :within_limits, :one_at_a_time, on: :create

  scope :latest_first, -> { order(created_at: :desc) }
  # A test that never finished, because its job died, stops counting after two minutes.
  scope :running, -> { where(finished_at: nil, created_at: 2.minutes.ago..) }

  after_create_commit -> { LoadTestJob.perform_later(self) }
  # Open pages of the Verwaltung reload themselves when a test starts or finishes.
  after_commit -> { broadcast_refresh_later_to :load_tests }

  def running? = finished_at.nil?
  def elapsed = (Time.current - created_at).clamp(0, seconds).round(1)

  # Takes the milliseconds of every page view and order, nil for each that failed.
  def finish!(browsing:, ordering:)
    update! browsing: measure(browsing), ordering: measure(ordering), finished_at: Time.current
  end

  # The same sentence and table for the AI and for the Verwaltung.
  def summary = running? ? "Lasttest #{id} läuft noch (#{settings})." : "Lasttest #{id}: #{settings}."
  def settings = "#{seconds} s · #{per_second browse_per_second, "Aufruf", "Aufrufe"} · #{per_second orders_per_second, "Bestellung", "Bestellungen"}"

  def failures = [ browsing, ordering ].compact.sum { _1["errors"] }

  def rows
    { "Aufrufe" => browsing, "Bestellungen" => ordering }.map do |label, result|
      [ label, result["count"], "#{result["p50"]} ms", "#{result["p95"]} ms", result["errors"] ]
    end
  end

  private
    def per_second(count, one, many) = "#{count} #{count == 1 ? one : many}/s"

    def measure(milliseconds)
      times = milliseconds.compact.sort
      { "count" => milliseconds.size, "errors" => milliseconds.count(nil), "p50" => percentile(times, 0.5), "p95" => percentile(times, 0.95) }
    end

    # Nearest rank: the smallest time that share of all requests stayed within.
    def percentile(sorted, share)
      sorted[(share * sorted.size).ceil - 1] if sorted.any?
    end

    def within_limits
      LIMITS.each do |setting, limit|
        errors.add setting, "darf höchstens #{limit} sein" if self[setting].to_i > limit
      end
    end

    def one_at_a_time
      errors.add :base, "Es läuft schon ein Lasttest" if LoadTest.running.exists?
    end
end
