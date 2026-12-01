class OrdersController < ApplicationController
  def index
    @orders = Current.user.orders.includes(items: { product: { images_attachments: :blob } }).order(created_at: :desc)
  end

  def show
    @order = Current.user.orders.find(params[:id])
  end
end
