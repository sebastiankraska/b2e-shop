class UpdateOrderStatusTool < ApplicationTool
  tool_name "update_order_status"
  description "Versendet oder storniert eine eingegangene Bestellung. " \
    "Stornieren bucht den Bestand zurück. Versendet und storniert sind endgültig."
  changes destructive: true
  input_schema properties: { order_id: { type: "integer" }, status: { type: "string", enum: Order.statuses.keys } },
    required: [ "order_id", "status" ]

  def self.call(order_id:, status:)
    order = Order.find(order_id)
    order.move_to(status) or raise ActiveRecord::RecordInvalid, order

    restocked = " Der Bestand ist zurückgebucht." if order.cancelled?
    reply "Bestellung #{order.id} ist jetzt: #{status_name order.status}.#{restocked}", { order: order_data(order) }
  rescue ActiveRecord::RecordNotFound
    refuse "Eine Bestellung mit der Nummer #{order_id} gibt es nicht."
  rescue ActiveRecord::RecordInvalid => invalid
    reply "Nicht geändert: #{invalid.record.errors.full_messages.to_sentence}"
  end
end
