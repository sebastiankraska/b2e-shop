# The shop as an MCP server, reached over HTTP (McpController). It is the
# administrator's: their agent runs the shop with these tools. Employees shop in the browser.
module ShopServer
  TOOLS = [
    ShopHealthTool, RecentErrorsTool, ListImportsTool, ImportChangesTool, StopImportTool, UndoImportTool,
    RunOrderTestTool, RunLoadTestTool, LoadTestResultTool,
    ListAllOrdersTool, UpdateOrderStatusTool, ListLowStockTool
  ]

  # Locally and in tests, every answer is checked against its tool's output schema.
  CONFIGURATION = MCP::Configuration.new(validate_tool_call_results: Rails.env.local?)

  def self.build = MCP::Server.new(name: "nordfunk", tools: TOOLS, configuration: CONFIGURATION)
end
