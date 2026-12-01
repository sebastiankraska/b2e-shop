class ShopHealthTool < ApplicationTool
  tool_name "shop_health"
  description "Wie geht es dem Shop gerade? Gemessen: wie schnell die Seiten antworten und wie lange es dauert, eine Zeile " \
    "in die Datenbank zu schreiben. Dazu Fehler der letzten Stunde, letzter Bestelltest und Lasttest, ein laufender Import, " \
    "die Version und seit wann sie läuft. Nur Fakten, keine Deutung. Auffälliges steht im ersten Satz."
  read_only
  output_schema properties: {
    health: {
      type: "object", required: %w[ healthy problems probes revision started_at rows ],
      properties: {
        healthy: { type: "boolean" },
        problems: { type: "array", items: { type: "string" } },
        probes: { type: "object", additionalProperties: { type: %w[ integer null ] }, description: "Millisekunden, null wenn es nicht ging" },
        revision: { type: "string" },
        started_at: { type: "string" },
        rows: { type: "array", items: { type: "array", prefixItems: [ { type: "string" }, { type: %w[ string integer ] } ] } }
      }
    }
  }, required: %w[ health ]

  def self.call
    health = ShopHealth.new
    data = { healthy: health.healthy?, problems: health.problems, probes: health.probes, revision: health.revision,
      started_at: health.started_at.iso8601, rows: health.rows }

    reply "#{health.summary}\n\n#{table [ "", "" ], health.rows}", { health: data }
  end
end
