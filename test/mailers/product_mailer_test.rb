require "test_helper"

class ProductMailerTest < ActionMailer::TestCase
  test "in_stock" do
    mail = ProductMailer.with(product: products(:tshirt), subscriber: subscribers(:david)).in_stock
    assert_equal "T-Shirt ist wieder da", mail.subject
    assert_equal [ "david@example.org" ], mail.to
    assert_equal [ "shop@nordfunk.example" ], mail.from
    assert_match "Gute Nachricht!", mail.body.encoded
  end
end
