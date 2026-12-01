# The shop as a Model Context Protocol server, so the administrator's AI agent can run it.
# Every tool call is kept as an McpCall, the audit log of what agents did.
class McpController < ApplicationController
  allow_unauthenticated_access
  skip_forgery_protection
  before_action :authenticate_admin_by_token

  def create
    started = Time.current
    answer = ShopServer.build.handle_json(request.raw_post)
    McpCall.record(user: @user, request: request.raw_post, started:)

    answer ? render(json: answer) : head(:accepted)
  end

  private
    # Only the administrator works through MCP. Employees shop in the browser.
    def authenticate_admin_by_token
      @user = authenticate_with_http_token { |token| User.find_by(mcp_token: token) }
      return request_http_token_authentication unless @user

      render plain: "Über MCP arbeitet nur die Verwaltung. Eingekauft wird im Browser.", status: :forbidden unless @user.admin?
    end
end
