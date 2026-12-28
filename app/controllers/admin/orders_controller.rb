class Admin::OrdersController < ApplicationController
  before_action :require_admin

  # Real orders by default. Test orders come from order and load tests and from the administrator.
  KINDS = { "real" => { test: false }, "test" => { test: true }, "all" => {} }

  # Load tests leave thousands of orders, so the list comes in pages, and each stays quick.
  PER_PAGE = 50

  def index
    @kind = params[:kind].presence_in(KINDS.keys) || "real"
    @status = params[:status].presence_in(Order.statuses.keys)
    @kind_counts = KINDS.transform_values { Order.where(_1).count }

    orders = Order.where(KINDS[@kind])
    @counts = orders.group(:status).count
    orders = orders.where(status: @status) if @status
    @total = orders.count
    @pages = [ @total.fdiv(PER_PAGE).ceil, 1 ].max
    @page = params[:page].to_i.clamp(1, @pages)
    @orders = orders.includes(:user, items: { product: { images_attachments: :blob } }).order(created_at: :desc)
      .offset((@page - 1) * PER_PAGE).limit(PER_PAGE)
  end

  def show
    @order = Order.find(params[:id])
  end

  def update
    order = Order.find(params[:id])

    if order.move_to(params.expect(order: [ :status ])[:status])
      redirect_back_or_to admin_orders_path, notice: notice_for(order)
    else
      redirect_back_or_to admin_orders_path, alert: order.errors.full_messages.to_sentence
    end
  end

  private
    def notice_for(order)
      if order.cancelled?
        "Bestellung #{order.id} ist storniert, der Bestand ist zurückgebucht."
      else
        "Bestellung #{order.id} ist versendet."
      end
    end
end
