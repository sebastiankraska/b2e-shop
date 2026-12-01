class RecentErrorsTool < ApplicationTool
  tool_name "recent_errors"
  description "Die neuesten Fehler, die der Shop nicht abfangen konnte, mit Zeit, Art und Meldung. " \
    "E-Mail-Adressen und Schlüssel sind ausgeblendet."
  input_schema properties: { limit: { type: "integer", description: "Wie viele, Standard 10" } }
  read_only

  def self.call(limit: 10)
    errors = ShopError.latest_first.limit(limit.clamp(1, 50))
    return reply "Keine Fehler." if errors.none?

    rows = errors.map { [ I18n.l(_1.created_at, format: :short), _1.kind, _1.message.truncate(120) ] }
    reply table([ "Zeit", "Art", "Meldung" ], rows), { errors: errors.as_json(only: %i[ kind message source created_at ]) }
  end
end
