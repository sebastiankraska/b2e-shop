# Unhandled errors from requests and jobs go to the shop's own list (ShopError).
Rails.application.config.after_initialize { Rails.error.subscribe(ShopError::Recorder.new) }
