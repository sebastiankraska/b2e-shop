require "test_helper"

class Admin::LoadTestsControllerTest < ActionDispatch::IntegrationTest
  setup { sign_in_as users(:admin) }

  test "the Verwaltung starts a preset and sees the same table as the AI" do
    post admin_load_tests_path(preset: "Klein")
    load_test = LoadTest.last
    assert_equal LoadTest::PRESETS["Klein"], load_test.slice(:browse_per_second, :orders_per_second, :seconds).symbolize_keys
    follow_redirect!
    assert_select ".progress[style*='--seconds: 10s']"

    load_test.finish! browsing: [ 10, 20, 30 ], ordering: [ 40 ]
    get admin_load_tests_path
    assert_select ".results tbody tr", 2
    assert_select ".results tbody tr:first-child", /Aufrufe\s*3\s*20 ms\s*30 ms\s*0/
  end

  test "a second test waits for the first" do
    post admin_load_tests_path(preset: "Klein")
    post admin_load_tests_path(preset: "Klein")
    assert_equal "Es läuft schon ein Lasttest", flash[:alert]
  end
end
