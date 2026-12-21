# Every error the shop did not handle, in its own list, so the Verwaltung and its
# agent can look without reading server logs. Addresses and keys are blanked out.
class ShopError < ApplicationRecord
  scope :latest_first, -> { order(created_at: :desc) }
  scope :last_hour, -> { where(created_at: 1.hour.ago..) }

  KEY = /\b(?=\w*\d)(?=\w*[A-Za-z])[A-Za-z0-9]{20,}\b/ # long, with letters and digits

  def self.record(error, source:)
    create! kind: error.class.name, message: redact(error.message), source:
  end

  def self.redact(text)
    text.gsub(/[\w.+-]+@[\w-]+(\.[\w-]+)+/, "[E-Mail]").gsub(KEY, "[Schlüssel]")
  end

  # Subscribed to Rails.error in config/initializers/shop_errors.rb.
  class Recorder
    def report(error, handled:, severity:, context:, source: nil)
      ShopError.record(error, source:) unless handled
    rescue StandardError
      # Recording must never cause an error of its own.
    end
  end
end
