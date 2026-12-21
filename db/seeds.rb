# Demo data for development. Passwords are for the local machine only.

User.find_or_create_by!(email_address: "admin@nordfunk.example") do |user|
  user.name = "Administrator"
  user.password = "nordfunk-admin"
  user.admin = true
end

User.find_or_create_by!(email_address: "mitarbeiter@nordfunk.example") do |user|
  user.name = "Jana Peters"
  user.password = "nordfunk"
end

# Real devices with checked facts, taken from the earlier shop. The pictures are drawings, not photos.
YAML.load_file(Rails.root.join("db/seeds/products.yml")).each do |device|
  Product.find_or_create_by!(name: device["name"]) do |product|
    product.assign_attributes device.slice("category", "price", "list_price", "inventory_count")
    product.description = "#{device["variant"]}. #{device["description"]}"

    device["images"].each do |file|
      product.images.attach io: File.open(Rails.root.join("db/seeds/images", file)), filename: file
    end
  end
end

# The supplier's list as it came the last three nights at two o'clock, read for real,
# and two order tests of the last hours: so that today has a usual to be compared with.
require "active_support/testing/time_helpers"
extend ActiveSupport::Testing::TimeHelpers

if ProductImport.none?
  3.downto(1) { |night| travel_to(night.days.ago.change(hour: 2)) { ProductImport.receive.read_now } }
  [ 2, 1 ].each { |hours| travel_to(hours.hours.ago) { OrderTestRun.perform! } }
end
