require "net/http"

# Measures the shop: a page over HTTP, as a visitor would ask for it, through
# the whole stack, and a write to its database. The load test and the health check use it.
module ShopProbe
  extend self

  # As CloudFront would ask: over HTTPS, and with the secret only our distribution sends.
  HEADERS = { "X-Forwarded-Proto" => "https", "X-Origin-Secret" => ENV["ORIGIN_SECRET"] }.compact

  # Milliseconds for one page, or nil if it did not answer with success.
  def visit(path)
    uri = URI.join(ENV.fetch("SHOP_URL", "http://localhost:3000"), path)

    measure do
      # When a request of this shop asks the shop itself, the other request may need to load code meanwhile.
      ActiveSupport::Dependencies.interlock.permit_concurrent_loads do
        Net::HTTP.start(uri.host, uri.port, use_ssl: uri.scheme == "https", open_timeout: 2, read_timeout: 10) do |http|
          http.get(uri.request_uri, HEADERS).is_a?(Net::HTTPSuccess)
        end
      end
    end
  end

  # Milliseconds to write one row, or nil if it could not. SQLite lets one writer in
  # at a time, so this is also how long others keep the database to themselves.
  # Rolled back, even inside another transaction: it leaves nothing behind.
  def write
    measure do
      ApplicationRecord.transaction(requires_new: true) do
        Product.limit(1).touch_all
        raise ActiveRecord::Rollback
      end
      true
    end
  end

  # How many milliseconds the block took, or nil if it failed.
  def measure
    started = now
    succeeded = yield
    ((now - started) * 1000).round if succeeded
  rescue StandardError
    nil
  end

  private
    def now = Process.clock_gettime(Process::CLOCK_MONOTONIC)
end
