require "test_helper"
require Rails.root.join("lib/middleware/cloud_front_origin")

class CloudFrontOriginTest < ActiveSupport::TestCase
  ECHO = ->(env) { [ 200, {}, [ [ env["REMOTE_ADDR"], env["HTTP_X_FORWARDED_FOR"], env["HTTP_X_FORWARDED_HOST"], env["HTTP_X_ORIGIN_SECRET"] ].inspect ] ] }

  test "does nothing without a secret" do
    status, _, body = call(nil, "HTTP_X_FORWARDED_FOR" => "203.0.113.9")
    assert_equal 200, status
    assert_equal [ "10.0.0.2", "203.0.113.9", nil, nil ].inspect, body.first
  end

  test "turns away requests without the secret" do
    assert_equal 403, call("s3cret").first
    assert_equal 403, call("s3cret", "HTTP_X_ORIGIN_SECRET" => "guess").first
  end

  test "lets the container's health check in" do
    assert_equal 200, call("s3cret", "PATH_INFO" => "/up", "REMOTE_ADDR" => "127.0.0.1").first
    assert_equal 403, call("s3cret", "PATH_INFO" => "/up").first
  end

  test "takes the visitor's address from CloudFront and drops what the visitor could fake" do
    status, _, body = call("s3cret", "HTTP_X_ORIGIN_SECRET" => "s3cret", "HTTP_CLOUDFRONT_VIEWER_ADDRESS" => "198.51.100.10:46532",
      "HTTP_X_FORWARDED_FOR" => "1.2.3.4", "HTTP_X_FORWARDED_HOST" => "evil.example")
    assert_equal 200, status
    assert_equal [ "198.51.100.10", nil, nil, nil ].inspect, body.first
  end

  test "reads IPv6 viewer addresses" do
    _, _, body = call("s3cret", "HTTP_X_ORIGIN_SECRET" => "s3cret", "HTTP_CLOUDFRONT_VIEWER_ADDRESS" => "2001:db8::8a2e:370:7334:46532")
    assert_equal [ "2001:db8::8a2e:370:7334", nil, nil, nil ].inspect, body.first
  end

  test "keeps the connecting address when CloudFront sends none" do
    _, _, body = call("s3cret", "HTTP_X_ORIGIN_SECRET" => "s3cret", "HTTP_CLOUDFRONT_VIEWER_ADDRESS" => "nonsense")
    assert_equal [ "10.0.0.2", nil, nil, nil ].inspect, body.first
  end

  private
    def call(secret, env = {})
      CloudFrontOrigin.new(ECHO, secret: secret).call({ "PATH_INFO" => "/", "REMOTE_ADDR" => "10.0.0.2" }.merge(env))
    end
end
