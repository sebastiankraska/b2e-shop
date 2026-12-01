class RunLoadTestTool < ApplicationTool
  limits = LoadTest::LIMITS

  tool_name "run_load_test"
  description "Startet einen kurzen Lasttest gegen diesen Shop, mit Seitenaufrufen und echten Testbestellungen " \
    "pro Sekunde. Höchstens #{limits[:browse_per_second]} Aufrufe/s, #{limits[:orders_per_second]} Bestellungen/s und #{limits[:seconds]} Sekunden, " \
    "immer nur einer zur Zeit. Das Ergebnis gibt es danach mit load_test_result."
  changes destructive: false
  input_schema properties: {
    browse_per_second: { type: "integer", description: "Seitenaufrufe pro Sekunde" },
    orders_per_second: { type: "integer", description: "Testbestellungen pro Sekunde" },
    seconds: { type: "integer", description: "Dauer in Sekunden" }
  }, required: %w[ browse_per_second orders_per_second seconds ]

  def self.call(browse_per_second:, orders_per_second:, seconds:)
    load_test = LoadTest.create!(browse_per_second:, orders_per_second:, seconds:)

    reply "Lasttest #{load_test.id} läuft, das Ergebnis gibt es in etwa #{load_test.seconds} Sekunden mit load_test_result.",
      { load_test: load_test.as_json(only: %i[ id browse_per_second orders_per_second seconds ]) }
  rescue ActiveRecord::RecordInvalid => invalid
    reply "Nicht gestartet: #{invalid.record.errors.full_messages.to_sentence}"
  end
end
