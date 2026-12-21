# How the shop is doing right now, for the Verwaltung and its agent: how fast its pages
# answer and a write goes through, errors in the last hour, the latest order and load
# tests, a running import, and which version runs since when.
#
# Facts only. What is slow or failing is listed under problems; why, it leaves to whoever reads it.
class ShopHealth
  PAGES = { "Startseite" => "/", "Geräteliste" => "/products" }
  SLOW = { page: 1000, write: 100 } # milliseconds

  def pages = @pages ||= PAGES.transform_values { ShopProbe.visit(_1) }
  def write = @write ||= ShopProbe.write
  def errors = ShopError.last_hour.latest_first
  def order_test = OrderTestRun.latest_first.first
  def load_test = LoadTest.latest_first.where.not(finished_at: nil).first
  def import = ProductImport.running.latest_first.first
  def revision = Rails.configuration.x.revision
  def started_at = Rails.configuration.x.started_at
  def probes = { **pages, "Schreiben" => write }

  def problems
    [ *pages.filter_map { |name, milliseconds| slow name, milliseconds, SLOW[:page] },
      slow("Schreiben", write, SLOW[:write]),
      ("#{errors.count} Fehler in der letzten Stunde" if errors.any?),
      ("der letzte Lasttest hatte #{load_test.failures} Fehler" if load_test&.failures&.positive?),
      ("der letzte Bestelltest war #{order_test.state_name.downcase}" if order_test && order_test.state != "passed") ].compact
  end

  def healthy? = problems.none?
  def summary = healthy? ? "Alles in Ordnung." : "Auffällig: #{problems.to_sentence}."

  # The same facts for the AI's table and the Verwaltung's page.
  def rows
    [ *pages.map { |name, milliseconds| [ name, time(milliseconds) ] },
      [ "Schreiben, eine Zeile", time(write) ],
      [ "Fehler, letzte Stunde", errors.count ],
      [ "Laufender Import", import ? "Import #{import.id} (#{import.file.filename}) seit #{Clock.at import.created_at}" : "keiner" ],
      [ "Letzter Bestelltest", order_test ? order_test.summary : "noch keiner" ],
      [ "Letzter Lasttest", load_test ? "#{load_test.settings}, p95 #{load_test.browsing["p95"]} ms, #{load_test.failures} Fehler" : "noch keiner" ],
      [ "Version", "#{revision}, läuft seit #{Clock.at started_at}" ] ]
  end

  private
    def slow(name, milliseconds, limit)
      if milliseconds.nil? then "#{name} antwortet nicht"
      elsif milliseconds > limit then "#{name} braucht #{milliseconds.to_fs(:delimited)} ms"
      end
    end

    def time(milliseconds) = milliseconds ? "#{milliseconds.to_fs(:delimited)} ms" : "antwortet nicht"
end
