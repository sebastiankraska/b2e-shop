require "test_helper"

class Admin::HealthsControllerTest < ActionDispatch::IntegrationTest
  setup { sign_in_as users(:admin) }

  test "shows the same sentence and facts as the AI" do
    ShopError.record(RuntimeError.new("Boom"), source: "test")
    get admin_health_path

    assert_select ".health.unhealthy", ShopHealth.new.summary
    assert_select ".facts th", "Version"
    assert_select ".error-list li", /RuntimeError.*Boom/m
  end

  test "the old address leads here" do
    get "/admin/zustand"
    assert_redirected_to "/admin/health"
  end

  test "lists what agents did" do
    post mcp_path, as: :json, headers: { "Authorization" => "Bearer admin-token" },
      params: { jsonrpc: "2.0", id: 1, method: "tools/call", params: { name: "list_low_stock", arguments: {} } }

    get admin_mcp_calls_path
    assert_select ".activity tbody tr", /Administrator.*list_low_stock/m
  end
end
