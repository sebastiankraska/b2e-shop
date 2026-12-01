class ImportChangesTool < ApplicationTool
  tool_name "import_changes"
  description "Was ein Import an den Geräten geändert hat, ohne Nummer der neueste: je Gerät und Feld der Wert vor dem Import, " \
    "der Wert, den er geschrieben hat, und der Wert jetzt. Dazu, ob seine Änderung noch gilt, zurückgesetzt ist oder seitdem anders geändert wurde."
  input_schema properties: { import_id: { type: "integer" } }
  read_only
  output_schema properties: {
    import_id: { type: "integer" },
    changes: {
      type: "array",
      items: {
        type: "object", required: %w[ product field before after now state ],
        properties: {
          product: { type: "string" }, field: { enum: ProductImport::FIELDS.keys },
          before: { type: %w[ number null ] }, after: { type: %w[ number null ] }, now: { type: %w[ number null ] },
          state: { enum: %w[ standing undone changed_since ] }
        }
      }
    }
  }, required: %w[ import_id changes ]

  def self.call(import_id: nil)
    import = import_id ? ProductImport.find(import_id) : ProductImport.latest_first.first!
    changes = import.product_changes.includes(:product)
    data = { import_id: import.id, changes: changes.map { change_data _1 } }
    return reply import.changes_summary, data if changes.none?

    rows = changes.map { |change| [ change.product.name, ProductImport::FIELDS[change.field], *values(change), change.state_name ] }
    reply "#{import.changes_summary}\n\n#{table [ "Gerät", "Feld", "Vorher", "Vom Import", "Jetzt", "Stand" ], rows}", data
  rescue ActiveRecord::RecordNotFound
    refuse "Diesen Import gibt es nicht."
  end

  def self.values(change) = [ change.before, change.after, change.now ].map { ProductImport.show change.field, _1 }

  def self.change_data(change)
    { product: change.product.name, field: change.field, state: change.state, **change.slice(:before, :after, :now).transform_values { _1&.to_f } }
  end
  private_class_method :values, :change_data
end
