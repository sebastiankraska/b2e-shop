class Admin::InventoriesController < ApplicationController
  before_action :require_admin

  def show
    @products = Product.with_attached_images.order(:inventory_count, :name)
  end
end
