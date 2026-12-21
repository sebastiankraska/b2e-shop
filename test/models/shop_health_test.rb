require "test_helper"

class ShopHealthTest < ActiveSupport::TestCase
  test "says what is odd: pages that do not answer, errors, a red order test" do
    ShopError.record(RuntimeError.new("Boom"), source: "test")
    Product.update_all(inventory_count: 0)
    OrderTestRun.perform!

    health = ShopHealth.new
    assert_not health.healthy?
    assert_equal "Auffällig: Startseite antwortet nicht, Geräteliste antwortet nicht, 1 Fehler in der letzten Stunde und der letzte Bestelltest war rot.", health.summary
  end

  test "a slow order test and a load test with errors are odd too" do
    OrderTestRun.create!(steps: [ { "name" => "Bestellen", "passed" => true, "milliseconds" => 2_300 } ])
    LoadTest.create!(browse_per_second: 1, orders_per_second: 1, seconds: 1).finish!(browsing: [ 10, nil ], ordering: [ 20 ])

    assert_equal [ "der letzte Lasttest hatte 1 Fehler", "der letzte Bestelltest war langsam" ], ShopHealth.new.problems.last(2)
  end

  test "measures a real write, and leaves nothing behind" do
    assert_no_changes -> { Product.maximum(:updated_at) } do
      assert_operator ShopProbe.write, :<, ShopHealth::SLOW[:write]
    end
  end

  test "a running import is a fact with its start, not a problem" do
    import = ProductImport.start!(file_fixture("lieferant.csv"))
    health = ShopHealth.new

    assert_equal "Import #{import.id} (lieferant.csv) seit #{Clock.at import.created_at}", health.rows.to_h["Laufender Import"]
    assert_no_match "Import", health.summary
  end

  test "lists the same facts for the AI and the Verwaltung" do
    assert_equal [ "Startseite", "Geräteliste", "Schreiben, eine Zeile", "Fehler, letzte Stunde", "Laufender Import", "Letzter Bestelltest", "Letzter Lasttest", "Version" ],
      ShopHealth.new.rows.map(&:first)
    assert_match(/, läuft seit \d\d:\d\d\z/, ShopHealth.new.rows.to_h["Version"])
  end
end
