# Everything AI agents did in the shop, newest first: the audit log.
class Admin::McpCallsController < ApplicationController
  before_action :require_admin

  def index
    @calls = McpCall.includes(:user).latest_first.limit(100)
  end
end
