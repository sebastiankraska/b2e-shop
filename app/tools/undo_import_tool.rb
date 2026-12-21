class UndoImportTool < ApplicationTool
  tool_name "undo_import"
  description "Setzt zurück, was ein gestoppter oder fertiger Import an den Geräten geändert hat: jeden Wert auf den von vorher, " \
    "aber nur, wo noch der Wert des Imports steht. Was jemand seitdem geändert hat, bleibt. Ändert Preise und Bestand: Frag vorher den Menschen."
  input_schema properties: { import_id: { type: "integer" } }, required: [ "import_id" ]
  changes destructive: true

  def self.call(import_id:)
    import = ProductImport.find(import_id)
    return reply "Import #{import.id} läuft noch. Erst stoppen, dann zurücksetzen." if import.running?

    undone = import.undo!.map { "#{_1.product.name}: #{ProductImport::FIELDS[_1.field]} wieder #{ProductImport.show _1.field, _1.before}" }
    reply "Zurückgesetzt, was Import #{import.id} geändert hatte: #{undone.to_sentence.presence || "nichts mehr"}."
  rescue ActiveRecord::RecordNotFound
    refuse "Diesen Import gibt es nicht."
  end
end
