# A supplier's list of prices and stock, read into the shop. It only updates
# devices the shop already has; every other line is rejected with a reason, and
# a line that would change nothing is skipped. Every value it changes is kept as
# a Change, so that it can be checked and undone.
#
# It reads in batches, one transaction each. While a batch is written, nobody
# else can write: carts and orders wait until it is done.
class ProductImport < ApplicationRecord
  SUPPLIER_FILE = Rails.root.join("db/imports/lieferant.csv")
  FIELDS = { "price" => "Mitarbeiterpreis", "list_price" => "UVP", "inventory_count" => "Bestand" }
  BATCH = 1_000
  SHOWN_REJECTIONS = 20

  has_one_attached :file
  has_many :product_changes, -> { order(:id) }, class_name: "Change", dependent: :delete_all
  enum :status, { running: "running", finished: "finished", stopped: "stopped" }

  scope :latest_first, -> { order(created_at: :desc) }
  scope :by_status, -> { in_order_of(:status, %w[ running stopped finished ]).latest_first }

  validate :one_at_a_time, on: :create

  # A supplier's file arrives, as every night: name;price;list_price;inventory_count
  def self.receive(path = SUPPLIER_FILE)
    create! line_count: File.foreach(path).count - 1, file: { io: File.open(path), filename: File.basename(path) }
  end

  def self.start!(path = SUPPLIER_FILE) = receive(path).tap(&:read_later)

  # A field's value as people read it: euros for prices, a number for stock.
  def self.show(field, value) = field == "inventory_count" ? value&.to_i.to_s : ActiveSupport::NumberHelper.number_to_currency(value)

  def read_later = ProductImportJob.perform_later(self)

  # Each batch first looks whether someone stopped the import. It looks once it holds the
  # write lock, so a stop takes effect after the batch that is being written now.
  def read_now
    names = Set.new

    each_batch do |lines, first_number|
      transaction do
        return if reload.stopped?

        lines.each.with_index(first_number) { |line, number| read(line, number) }
        self.device_count = names.merge(lines.pluck("name")).size
        save!
      end
    end

    finish!
  end

  def finish! = update!(status: "finished", finished_at: Time.current)
  def stop! = update!(status: "stopped", finished_at: Time.current)

  def read_count = updated_count + unchanged_count + rejected_count
  def seconds = (finished_at || Time.current) - created_at

  def lines_per_second
    (read_count / seconds).round if seconds >= 1
  end

  # When it would be done at its pace so far, while it runs.
  def done_at
    Time.current + (line_count - read_count) / lines_per_second if running? && lines_per_second&.positive?
  end

  def duration
    if seconds < 1 then "unter 1 s"
    elsif seconds < 60 then "#{seconds.round} s"
    else "#{(seconds / 60).floor} min"
    end
  end

  # Puts back every value it changed that still stands. What someone changed since, it leaves alone.
  def undo! = transaction { product_changes.includes(:product).select(&:standing?).each(&:undo!) }

  # The same sentence for the AI and for the Verwaltung.
  def summary
    name = "Import #{id} (#{file.filename})"
    progress = "#{read_count.to_fs(:delimited)} von #{line_count.to_fs(:delimited)} Zeilen gelesen, davon " \
      "#{updated_count.to_fs(:delimited)} geändert, #{unchanged_count.to_fs(:delimited)} unverändert, #{rejected_count.to_fs(:delimited)} abgelehnt. " \
      "Sie nennen #{device_count.to_fs(:delimited)} verschiedene Geräte"

    case status
    when "running" then "#{name} läuft seit #{Clock.at created_at}: #{progress}.#{pace}"
    when "stopped" then "#{name}, gestartet #{Clock.at created_at}, wurde nach #{duration} gestoppt: #{progress}."
    else "#{name}, gestartet #{Clock.at created_at}, ist nach #{duration} fertig: #{progress}."
    end
  end

  def changes_summary
    standing = product_changes.count(&:standing?)
    "Import #{id} hat #{values product_changes.size} geändert. Davon gelten jetzt noch: #{standing.zero? ? "keiner" : standing}."
  end

  private
    def each_batch
      file.open do |io|
        io.set_encoding Encoding::UTF_8
        header = io.gets.chomp.split(";")
        io.each_line(chomp: true).each_slice(BATCH).with_index do |rows, index|
          yield rows.map { header.zip(_1.split(";", -1)).to_h }, index * BATCH + 2
        end
      end
    end

    def read(line, number)
      product = Product.find_by(name: line["name"]) or return reject(number, "#{line["name"]} gibt es im Shop nicht")
      product.assign_attributes line.slice(*FIELDS.keys)

      if !product.changed? then self.unchanged_count += 1
      elsif product.invalid? then reject number, "#{product.name}: #{product.errors.full_messages.to_sentence}"
      else
        product.changes.each { |field, (before, after)| remember product, field, before, after }
        product.save!
        self.updated_count += 1
      end
    end

    # The value before this import first changed it, and the last one it wrote.
    def remember(product, field, before, after)
      product_changes.find_or_initialize_by(product:, field:) { _1.before = before }.update!(after:)
    end

    def reject(number, reason)
      self.rejected_count += 1
      rejections << { "line" => number, "reason" => reason } if rejections.size < SHOWN_REJECTIONS
    end

    def values(count) = count == 1 ? "1 Wert" : "#{count} Werte"

    def pace
      " Etwa #{lines_per_second.to_fs(:delimited)} Zeilen pro Sekunde, fertig gegen #{Clock.at done_at}." if done_at
    end

    def one_at_a_time
      errors.add :base, "Es läuft schon Import #{ProductImport.running.pick(:id)}" if ProductImport.running.exists?
    end
end
