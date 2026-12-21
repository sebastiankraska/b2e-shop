# Before Rails reads the host or the remote address. See lib/middleware/cloud_front_origin.rb.
require Rails.root.join("lib/middleware/cloud_front_origin")
Rails.application.config.middleware.insert_before 0, CloudFrontOrigin
