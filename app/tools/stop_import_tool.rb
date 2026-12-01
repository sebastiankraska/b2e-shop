class StopImportTool < ApplicationTool
  tool_name "stop_import"
  description "Stoppt einen laufenden Produktimport nach dem Block, den er gerade schreibt. " \
    "Was er bis dahin gelesen hat, bleibt im Shop. Frag vorher den Menschen, ob du stoppen sollst."
  input_schema properties: { import_id: { type: "integer" } }, required: [ "import_id" ]
  changes destructive: true

  def self.call(import_id:)
    import = ProductImport.find(import_id)
    return reply "#{import.summary} Er läuft nicht mehr, es gibt nichts zu stoppen." unless import.running?

    import.stop!
    reply "#{import.summary} Er schreibt nur noch den Block zu Ende, den er gerade hat, höchstens #{ProductImport::BATCH.to_fs(:delimited)} Zeilen. " \
      "Danach ist die Datenbank wieder frei."
  rescue ActiveRecord::RecordNotFound
    refuse "Diesen Import gibt es nicht."
  end
end
