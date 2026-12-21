# An employee cancels their own order, as long as it has not been shipped.
class Orders::CancellationsController < ApplicationController
  def create
    order = Current.user.orders.find(params[:order_id])

    if order.update(status: "cancelled")
      redirect_to order, notice: "Bestellung #{order.id} ist storniert."
    else
      redirect_to order, alert: order.errors.full_messages.to_sentence
    end
  end
end
