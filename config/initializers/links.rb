# The shop's neighbours: the intro page, the KI demo and the code. The host knows their
# addresses (infra/host/deploy.sh); a link whose address is not set is left out.
Rails.application.config.x.links = {
  "Worum es geht" => ENV["INTRO_URL"],
  "KI-Demo" => ENV["DEMO_URL"],
  "Code" => ENV["SOURCE_URL"]
}.compact_blank
