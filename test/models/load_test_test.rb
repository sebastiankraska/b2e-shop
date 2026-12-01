require "test_helper"

class LoadTestTest < ActiveSupport::TestCase
  include ActiveJob::TestHelper

  test "starts its job when it is created" do
    assert_enqueued_with(job: LoadTestJob) { LoadTest.create!(LoadTest::PRESETS["Klein"]) }
  end

  test "keeps to its limits, and to one at a time" do
    too_much = LoadTest.new(browse_per_second: 500, orders_per_second: 1, seconds: 10)
    assert_not too_much.valid?
    assert_includes too_much.errors[:browse_per_second], "darf höchstens 100 sein"

    LoadTest.create!(LoadTest::PRESETS["Klein"])
    second = LoadTest.new(LoadTest::PRESETS["Klein"])
    assert_not second.valid?
    assert_includes second.errors[:base], "Es läuft schon ein Lasttest"
  end

  test "measures how many, p50, p95 and errors" do
    load_test = LoadTest.create!(LoadTest::PRESETS["Klein"])
    load_test.finish! browsing: [ *1..19, 100, nil ], ordering: [ 50 ]

    assert_equal [ "Aufrufe", 21, "10 ms", "19 ms", 1 ], load_test.rows.first
    assert_equal [ "Bestellungen", 1, "50 ms", "50 ms", 0 ], load_test.rows.last
    assert_not load_test.running?
  end

  test "tells open pages to reload when it finishes" do
    load_test = LoadTest.create!(browse_per_second: 1, orders_per_second: 0, seconds: 1)

    assert_enqueued_with job: Turbo::Streams::BroadcastStreamJob do
      load_test.finish! browsing: [ 10 ], ordering: []
    end
  end
end
