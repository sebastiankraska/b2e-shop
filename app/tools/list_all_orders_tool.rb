class ListAllOrdersTool < ApplicationTool
  tool_name "list_all_orders"
  description "Listet die Bestellungen aller Mitarbeiter, auf Wunsch nur mit einem Status."
  input_schema properties: { status: { type: "string", enum: Order.statuses.keys } }
  read_only

  def self.call(status: nil)
    orders = Order.real.includes(:user, items: :product).order(created_at: :desc)
    orders = orders.where(status:) if status

    text = orders.map { "Bestellung #{_1.id} von #{_1.user.name}: #{status_name _1.status}, #{money _1.total}" }.join("\n")
    reply text.presence || "Keine Bestellungen.", { orders: orders.map { order_data _1 } }
  end
end
