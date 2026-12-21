class OrderMailer < ApplicationMailer
  def received
    @order = params[:order]
    mail to: @order.user.email_address, subject: "Deine Bestellung #{@order.id} ist eingegangen"
  end
end
