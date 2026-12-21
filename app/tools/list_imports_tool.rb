class ListImportsTool < ApplicationTool
  tool_name "list_imports"
  description "Die neuesten Produktimporte der Lieferanten, laufende zuerst, mit Start, Dauer und Zeilen: geändert, unverändert, " \
    "abgelehnt, und wie viele verschiedene Geräte die Zeilen nennen. Ein laufender Import auch mit Tempo und wann er fertig wäre. Ein Import schreibt in Blöcken von " \
    "#{ProductImport::BATCH.to_fs(:delimited)} Zeilen, jeden in einer Transaktion. So lange hält er den Write-Lock, und jeder andere, der schreiben will, wartet."
  read_only
  output_schema properties: {
    imports: {
      type: "array",
      items: {
        type: "object", required: %w[ id file status line_count device_count updated_count unchanged_count rejected_count created_at finished_at lines_per_second done_at ],
        properties: {
          id: { type: "integer" }, file: { type: "string" }, status: { enum: ProductImport.statuses.keys },
          line_count: { type: "integer" }, device_count: { type: "integer" }, updated_count: { type: "integer" }, unchanged_count: { type: "integer" }, rejected_count: { type: "integer" },
          created_at: { type: "string" }, finished_at: { type: %w[ string null ] },
          lines_per_second: { type: %w[ integer null ] }, done_at: { type: %w[ string null ] }
        }
      }
    }
  }, required: %w[ imports ]

  def self.call
    imports = ProductImport.includes(file_attachment: :blob).by_status.limit(10)
    data = { imports: imports.map { _1.as_json(except: %i[ rejections updated_at ], methods: %i[ lines_per_second done_at ]).merge(file: _1.file.filename.to_s) } }
    return reply "Noch kein Import.", data if imports.none?

    header = [ "Import", "Datei", "Start", "Stand", "Gelesen", "Geräte", "Geändert", "Unverändert", "Abgelehnt", "Dauer" ]
    reply "#{imports.first.summary}\n\n#{table header, imports.map { row _1 }}", data
  end

  def self.row(import)
    [ import.id, import.file.filename, Clock.at(import.created_at), ProductImport.human_attribute_name("status.#{import.status}"),
      "#{import.read_count.to_fs(:delimited)} / #{import.line_count.to_fs(:delimited)}",
      *[ import.device_count, import.updated_count, import.unchanged_count, import.rejected_count ].map { _1.to_fs(:delimited) }, import.duration ]
  end
  private_class_method :row
end
