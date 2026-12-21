# The administrator's key for their AI agent.
class AiAccessesController < ApplicationController
  before_action :require_admin
  # In the demo everyone shares the one admin account, so a new key would cut off every agent.
  before_action -> { head :forbidden if Rails.configuration.x.demo_logins }, only: :create

  def show
    Current.user.regenerate_mcp_token unless Current.user.mcp_token
  end

  def create
    Current.user.regenerate_mcp_token
    redirect_to ai_access_path, notice: "Neuer Schlüssel. Der alte gilt nicht mehr."
  end
end
