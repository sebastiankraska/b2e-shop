class RunOrderTestTool < ApplicationTool
  tool_name "run_order_test"
  description "Prüft, ob Bestellen funktioniert. Ein Test-Mitarbeiter bestellt wirklich das günstigste Gerät " \
    "und storniert es gleich wieder. Jeder Schritt kommt mit seiner Dauer zurück. Grün, langsam (alle Schritte zusammen über " \
    "#{OrderTestRun::SLOW} ms) oder rot. Die Testbestellung bleibt als „Test“ sichtbar."
  changes destructive: false
  output_schema properties: {
    order_test: {
      type: "object", required: %w[ id state order_id steps ],
      properties: {
        id: { type: "integer" },
        state: { enum: %w[ passed slow failed ] },
        order_id: { type: %w[ integer null ] },
        steps: {
          type: "array",
          items: {
            type: "object", required: %w[ name passed milliseconds ],
            properties: { name: { type: "string" }, passed: { type: "boolean" }, milliseconds: { type: "integer" }, error: { type: "string" } }
          }
        }
      }
    }
  }, required: %w[ order_test ]

  def self.call
    run = OrderTestRun.perform!
    steps = run.steps.map { [ _1["passed"] ? "✓" : "✗", [ _1["name"], _1["error"] ].compact.join(": "), "#{_1["milliseconds"]} ms" ] }

    reply "#{run.summary}\n\n#{table [ "", "Schritt", "Dauer" ], steps}", { order_test: run.as_json(only: %i[ id order_id steps ], methods: :state) }
  end
end
