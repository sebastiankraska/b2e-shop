class LoadTestResultTool < ApplicationTool
  tool_name "load_test_result"
  description "Das Ergebnis eines Lasttests, ohne Nummer das des letzten: Anzahl, p50, p95 und Fehler, " \
    "für Seitenaufrufe und Bestellungen."
  input_schema properties: { load_test_id: { type: "integer" } }
  read_only

  # Count, errors, p50 and p95 of page views or orders; null while the test runs.
  MEASURE = {
    type: %w[ object null ], required: %w[ count errors p50 p95 ],
    properties: { count: { type: "integer" }, errors: { type: "integer" }, p50: { type: %w[ integer null ] }, p95: { type: %w[ integer null ] } }
  }

  output_schema properties: {
    load_test: {
      type: "object", required: %w[ id browse_per_second orders_per_second seconds browsing ordering finished_at ],
      properties: {
        id: { type: "integer" }, browse_per_second: { type: "integer" }, orders_per_second: { type: "integer" }, seconds: { type: "integer" },
        browsing: MEASURE, ordering: MEASURE, finished_at: { type: %w[ string null ] }
      }
    }
  }, required: %w[ load_test ]

  def self.call(load_test_id: nil)
    load_test = load_test_id ? LoadTest.find(load_test_id) : LoadTest.latest_first.first!
    text = load_test.running? ? load_test.summary : "#{load_test.summary}\n\n#{table [ "", "Anzahl", "p50", "p95", "Fehler" ], load_test.rows}"

    reply text, { load_test: load_test.as_json(except: %i[ created_at updated_at ]) }
  rescue ActiveRecord::RecordNotFound
    refuse "Diesen Lasttest gibt es nicht."
  end
end
