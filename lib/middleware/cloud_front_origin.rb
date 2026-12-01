require "ipaddr"

# The public demo sits behind CloudFront (infra/edge.tf). The host's port 80 is open to all of
# CloudFront, not only to our distribution, so a request also has to carry the secret header
# our distribution adds. Without ORIGIN_SECRET (development, tests, other hosts) this does nothing.
#
# CloudFront passes on every header the visitor sent. The shop's cache key holds none of them,
# so headers that would change the host or the visitor's address are dropped here, and the
# address CloudFront saw becomes the remote address. Rate limits then count visitors,
# not CloudFront's servers.
class CloudFrontOrigin
  SECRET = "HTTP_X_ORIGIN_SECRET"
  VIEWER = "HTTP_CLOUDFRONT_VIEWER_ADDRESS"
  SPOOFABLE = %w[HTTP_X_FORWARDED_FOR HTTP_X_FORWARDED_HOST HTTP_X_FORWARDED_PROTO HTTP_X_FORWARDED_PORT
    HTTP_X_FORWARDED_SCHEME HTTP_FORWARDED HTTP_CLIENT_IP HTTP_X_REAL_IP].freeze
  FORBIDDEN = [ 403, { "content-type" => "text/plain" }, [ "Forbidden\n" ] ].freeze

  def initialize(app, secret: ENV["ORIGIN_SECRET"])
    @app = app
    @secret = secret.presence
  end

  def call(env)
    return @app.call(env) unless @secret
    # The container's own health check.
    return @app.call(env) if env["PATH_INFO"] == "/up" && loopback?(env["REMOTE_ADDR"])
    return FORBIDDEN.dup unless ActiveSupport::SecurityUtils.secure_compare(env.delete(SECRET).to_s, @secret)

    SPOOFABLE.each { |name| env.delete(name) }
    viewer = viewer_ip(env.delete(VIEWER))
    env["REMOTE_ADDR"] = viewer if viewer
    @app.call(env)
  end

  private
    # "198.51.100.10:46532" or "2001:db8::8a2e:370:7334:46532": the port comes last.
    def viewer_ip(value)
      IPAddr.new(value.to_s.rpartition(":").first).to_s
    rescue IPAddr::Error
      nil
    end

    def loopback?(address)
      IPAddr.new(address.to_s).loopback?
    rescue IPAddr::Error
      false
    end
end
