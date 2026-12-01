# The shop's health, as the AI's shop_health sees it, and its newest errors.
class Admin::HealthsController < ApplicationController
  before_action :require_admin

  def show
    @health = ShopHealth.new
    @errors = ShopError.latest_first.limit(20)
  end
end
