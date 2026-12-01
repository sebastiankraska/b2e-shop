require "test_helper"

class McpControllerTest < ActionDispatch::IntegrationTest
  include ActiveJob::TestHelper

  test "the admin's agent runs an order test, with the same sentence the Verwaltung shows" do
    text = call_tool("run_order_test")

    assert_match OrderTestRun.last.summary, text
    assert_match "| ✓ | Bestand ist zurück |", text
  end

  test "the admin's agent starts a load test within the limits and reads the result" do
    assert_match "läuft", call_tool("run_load_test", browse_per_second: 5, orders_per_second: 1, seconds: 5)
    assert_match "läuft noch", call_tool("load_test_result")

    LoadTest.last.finish! browsing: [ 10, 20 ], ordering: [ 30 ]
    assert_match "| Aufrufe | 2 | 10 ms | 20 ms | 0 |", call_tool("load_test_result")
  end

  test "the admin's agent hears why a load test did not start" do
    text = call_tool("run_load_test", browse_per_second: 1000, orders_per_second: 1, seconds: 5)
    assert_equal "Nicht gestartet: Seitenaufrufe pro Sekunde darf höchstens 100 sein", text
  end

  test "every tool call is kept, with who and what" do
    call_tool("list_all_orders", status: "received")

    call = McpCall.sole
    assert_equal [ users(:admin), "list_all_orders", { "status" => "received" } ], [ call.user, call.tool, call.arguments ]
  end

  test "the admin's agent sees how the shop is doing and its newest errors" do
    ShopError.record(RuntimeError.new("Boom"), source: "test")

    assert_match "Auffällig: Startseite antwortet nicht", call_tool("shop_health")
    assert_match "| RuntimeError | Boom |", call_tool("recent_errors")
  end

  test "the admin's agent finds the running import and stops it" do
    import = ProductImport.start!(file_fixture("lieferant.csv"))

    assert_match "| #{import.id} | lieferant.csv | #{Clock.at import.created_at} | Läuft | 0 / 3 | 0 |", call_tool("list_imports")
    assert_match "wurde nach unter 1 s gestoppt", call_tool("stop_import", import_id: import.id)
    assert import.reload.stopped?
  end

  test "the admin's agent sees what an import changed, and undoes it once stopped" do
    import = ProductImport.start!(file_fixture("teurer.csv"))
    assert_equal "Import #{import.id} läuft noch. Erst stoppen, dann zurücksetzen.", call_tool("undo_import", import_id: import.id)

    perform_enqueued_jobs
    assert_match "| Fairphone 6 | Mitarbeiterpreis | 449,00 € | 529,00 € | 529,00 € | gilt |", call_tool("import_changes")
    assert_equal "Zurückgesetzt, was Import #{import.id} geändert hatte: Fairphone 6: Mitarbeiterpreis wieder 449,00 €.",
      call_tool("undo_import", import_id: import.id)
    assert_match "Davon gelten jetzt noch: keiner.", call_tool("import_changes", import_id: import.id)
    assert_equal "undone", response.parsed_body.dig("result", "structuredContent", "changes", 0, "state")
  end

  test "the operations tools say what their data looks like, and keep to it" do
    list_tools
    schemas = response.parsed_body.dig("result", "tools").to_h { [ _1["name"], _1.dig("outputSchema", "required") ] }
    assert_equal [ "health" ], schemas["shop_health"]
    assert_equal [ "order_test" ], schemas["run_order_test"]

    hints = response.parsed_body.dig("result", "tools").to_h { [ _1["name"], _1["annotations"].values_at("readOnlyHint", "destructiveHint") ] }
    assert_equal [ [ true, false ], [ false, false ], [ false, true ] ], hints.values_at("shop_health", "run_order_test", "undo_import")

    call_tool("run_order_test")
    assert_equal [ "passed", "Bestellen" ], response.parsed_body.dig("result", "structuredContent", "order_test").then { [ _1["state"], _1.dig("steps", 2, "name") ] }
  end

  test "asking for something that is not there is a failed call" do
    assert_equal "Diesen Lasttest gibt es nicht.", call_tool("load_test_result", load_test_id: 0)
    assert response.parsed_body.dig("result", "isError")
  end

  test "the admin's agent sees what is running out" do
    assert_equal "#{products(:phone).id}: Fairphone 6, 2 auf Lager", call_tool("list_low_stock")
  end

  test "the replies also carry the facts as data for a card" do
    call_tool("list_low_stock")
    product = response.parsed_body.dig("result", "structuredContent", "products", 0)

    assert_equal({ "name" => "Fairphone 6", "price" => 449.0, "inventory_count" => 2 }, product.slice("name", "price", "inventory_count"))
  end

  test "the admin's agent sees every order and ships one" do
    order = orders(:first)

    assert_match "Bestellung #{order.id} von #{order.user.name}: Eingegangen", call_tool("list_all_orders", status: "received")
    assert_equal "Bestellung #{order.id} ist jetzt: Versendet.", call_tool("update_order_status", order_id: order.id, status: "shipped")
    assert order.reload.shipped?
  end

  test "the admin's agent cancels an order once, and the stock comes back" do
    order = orders(:first)

    assert_equal "Bestellung #{order.id} ist jetzt: Storniert. Der Bestand ist zurückgebucht.",
      call_tool("update_order_status", order_id: order.id, status: "cancelled")
    assert_equal "Nicht geändert: Die Bestellung ist schon „Storniert“, das bleibt so",
      call_tool("update_order_status", order_id: order.id, status: "received")
  end

  test "an employee's key opens nothing: they shop in the browser" do
    list_tools token: "one-token"

    assert_response :forbidden
    assert_equal "Über MCP arbeitet nur die Verwaltung. Eingekauft wird im Browser.", response.body
  end

  test "without a valid token there is no access" do
    list_tools token: "wrong"
    assert_response :unauthorized
  end

  private
    def list_tools(token: "admin-token")
      post mcp_path, as: :json, headers: { "Authorization" => "Bearer #{token}" }, params: { jsonrpc: "2.0", id: 1, method: "tools/list" }
    end

    def call_tool(name, token: "admin-token", **arguments)
      post mcp_path, as: :json, headers: { "Authorization" => "Bearer #{token}" },
        params: { jsonrpc: "2.0", id: 1, method: "tools/call", params: { name: name, arguments: arguments } }
      response.parsed_body.dig("result", "content", 0, "text")
    end
end
