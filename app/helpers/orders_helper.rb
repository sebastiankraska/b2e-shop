module OrdersHelper
  def status_name(status) = Order.human_attribute_name("status.#{status}")
end
