# Every tool an AI agent called, with who, what and how long. The Verwaltung's
# "KI-Aktivität" shows them: the audit log for everything an agent did.
class McpCall < ApplicationRecord
  belongs_to :user

  scope :latest_first, -> { order(created_at: :desc) }

  # Takes the raw JSON-RPC request; only tool calls are kept.
  def self.record(user:, request:, started:)
    message = JSON.parse(request)
    return unless message.is_a?(Hash) && message["method"] == "tools/call"

    create! user:, tool: message.dig("params", "name"), arguments: message.dig("params", "arguments") || {},
      milliseconds: ((Time.current - started) * 1000).round
  rescue JSON::ParserError
    nil
  end
end
