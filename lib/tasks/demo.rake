namespace :demo do
  desc "Der Export des Lieferanten wiederholt seine 13 Zeilen 77.000-mal, mit der UVP als Preis für Apples Geräte."
  task incident: :environment do
    header, *lines = File.readlines(ProductImport::SUPPLIER_FILE, chomp: true)
    catalog = Rails.root.join("tmp/lieferant-export-#{Date.current}.csv")

    # A broken export: the usual list again and again, a million lines for thirteen devices.
    # For Apple's devices it puts the UVP in the price column. It carries no stock, so the
    # order tests that run meanwhile keep their numbers.
    rows = lines.map do |line|
      name, price, list_price = line.split(";", -1)
      [ name, name.start_with?("Apple") ? list_price : price, list_price ].join(";")
    end
    File.write catalog, [ header.delete_suffix(";inventory_count"), *rows * 77_000 ].join("\n") + "\n"

    import = ProductImport.start!(catalog)

    # Stays here and shows how far the import got, until somebody stops it. Locally the
    # import runs inside this process, so it would end with it.
    while import.reload.running?
      puts import.summary
      sleep 10
    end
    puts import.summary
  end
end
