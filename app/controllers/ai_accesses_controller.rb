# The administrator's key for their AI agent.
class AiAccessesController < ApplicationController
  before_action :require_admin

  def show
    Current.user.regenerate_mcp_token unless Current.user.mcp_token
  end

  def create
    Current.user.regenerate_mcp_token
    redirect_to ai_access_path, notice: "Neuer Schlüssel. Der alte gilt nicht mehr."
  end
end
