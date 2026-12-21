# Tools for the administrator's AI agent. Each one calls the same models as the Verwaltung's pages.
# A reply carries text for the AI to read and, where useful, the same facts as
# data, so an app in the AI client can draw a card from them.
class ApplicationTool < MCP::Tool
  class << self
    # Hints for the AI client, which asks before a destructive call. Every tool
    # works on this shop only, never on the open world.
    def read_only = annotations(read_only_hint: true, destructive_hint: false, idempotent_hint: true, open_world_hint: false)
    def changes(destructive:) = annotations(read_only_hint: false, destructive_hint: destructive, idempotent_hint: false, open_world_hint: false)

    private
      def reply(text, data = MCP::Tool::Response::NOT_GIVEN)
        MCP::Tool::Response.new([ { type: "text", text: text } ], structured_content: data)
      end

      # Nothing to show: the AI reads why, and its client marks the call as failed.
      def refuse(text)
        MCP::Tool::Response.new([ { type: "text", text: text } ], error: true)
      end

      # A Markdown table: agents read it well, and terminals like Claude Code show it well.
      def table(header, rows)
        [ header, header.map { "---" }, *rows ].map { "| #{_1.join(" | ")} |" }.join("\n")
      end

      def money(amount)
        ActiveSupport::NumberHelper.number_to_currency(amount)
      end

      def status_name(status)
        Order.human_attribute_name("status.#{status}")
      end

      def product_data(product)
        { id: product.id, name: product.name, category: product.category, price: product.price.to_f,
          list_price: product.list_price&.to_f, inventory_count: product.inventory_count,
          picture: picture_path(product) }
      end

      # The small picture, as a path on this shop. Nil when the admin has uploaded none.
      def picture_path(product)
        image = product.images.first or return
        Rails.application.routes.url_helpers.rails_representation_path(image.variant(:card), only_path: true)
      end

      def order_data(order)
        { id: order.id, employee: order.user.name, status: order.status, created_on: order.created_at.to_date.iso8601, total: order.total.to_f,
          items: order.items.map { { quantity: _1.quantity, name: _1.product.name } } }
      end
  end
end
