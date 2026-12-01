require "test_helper"

class ProductImportTest < ActiveJob::TestCase
  test "updates the devices the shop has and rejects every other line, with a reason" do
    import = ProductImport.start!(file_fixture("lieferant.csv"))
    perform_enqueued_jobs

    assert_equal [ 429, 7 ], [ products(:phone).reload.price, products(:phone).inventory_count ]
    assert_match "3 von 3 Zeilen gelesen, davon 1 geändert, 0 unverändert, 2 abgelehnt. Sie nennen 3 verschiedene Geräte.", import.reload.summary
    assert_equal [ "Zeile 3: Nothing Phone (4) 11″ gibt es im Shop nicht", "Zeile 4: T-Shirt: Mitarbeiterpreis in Euro muss mindestens 0 sein" ],
      import.rejections.map { "Zeile #{_1["line"]}: #{_1["reason"]}" }
  end

  test "a line that changes nothing is skipped, not counted as updated" do
    ProductImport.start!(file_fixture("lieferant.csv"))
    perform_enqueued_jobs
    again = ProductImport.start!(file_fixture("lieferant.csv"))
    perform_enqueued_jobs

    assert_equal [ 0, 1, 2 ], again.reload.values_at(:updated_count, :unchanged_count, :rejected_count)
    assert_empty again.product_changes
  end

  test "counts the different devices, so a file that repeats itself shows" do
    import = ProductImport.start!(file_fixture("doppelt.csv"))
    perform_enqueued_jobs

    assert_equal [ 4, 2, 1, 3 ], import.reload.values_at(:line_count, :device_count, :updated_count, :unchanged_count)
    assert_match "Sie nennen 2 verschiedene Geräte.", import.summary
  end

  test "remembers every value it changed: before, what it wrote, and whether that still stands" do
    import = ProductImport.start!(file_fixture("lieferant.csv"))
    perform_enqueued_jobs

    assert_equal [ [ "inventory_count", 2, 7, "standing" ], [ "price", 449, 429, "standing" ] ],
      import.product_changes.map { [ _1.field, _1.before, _1.after, _1.state ] }
    assert_equal "Import #{import.id} hat 2 Werte geändert. Davon gelten jetzt noch: 2.", import.changes_summary
  end

  test "undo puts back what still stands, and leaves what someone changed since" do
    import = ProductImport.start!(file_fixture("lieferant.csv"))
    perform_enqueued_jobs
    products(:phone).update!(inventory_count: 6)

    assert_equal [ "price" ], import.undo!.map(&:field)
    assert_equal [ 449, 6 ], [ products(:phone).reload.price, products(:phone).inventory_count ]
    assert_equal %w[ changed_since undone ], import.product_changes.reload.map(&:state)
  end

  test "only one import runs at a time" do
    import = ProductImport.start!(file_fixture("lieferant.csv"))

    error = assert_raises(ActiveRecord::RecordInvalid) { ProductImport.start!(file_fixture("lieferant.csv")) }
    assert_equal "Es läuft schon Import #{import.id}", error.record.errors.full_messages.to_sentence
  end

  test "a running import says how fast it reads and when it would be done" do
    import = ProductImport.receive(file_fixture("lieferant.csv"))
    import.update!(created_at: 10.seconds.ago, line_count: 300, unchanged_count: 100)

    assert_equal 10, import.lines_per_second
    assert_in_delta 20.seconds.from_now, import.done_at, 1
    assert_match "Etwa 10 Zeilen pro Sekunde, fertig gegen #{Clock.at import.done_at}.", import.summary
  end

  test "a stopped import writes nothing more" do
    import = ProductImport.start!(file_fixture("lieferant.csv"))
    import.stop!
    perform_enqueued_jobs

    assert_equal 0, import.reload.read_count
    assert_equal 2, products(:phone).reload.inventory_count
  end
end
