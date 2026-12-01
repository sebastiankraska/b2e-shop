# Which version of the shop runs, and since when. The shop's health shows both, so that
# a deploy can be told apart from the time a problem began. A deploy sets REVISION; locally Git knows.
Rails.application.config.x.revision = ENV.fetch("REVISION") { `git rev-parse --short HEAD 2>/dev/null`.strip.presence || "unbekannt" }
Rails.application.config.x.started_at = Time.current
