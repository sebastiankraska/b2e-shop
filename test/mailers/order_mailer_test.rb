require "test_helper"

class OrderMailerTest < ActionMailer::TestCase
  test "received" do
    mail = OrderMailer.with(order: orders(:first)).received

    assert_equal "Deine Bestellung #{orders(:first).id} ist eingegangen", mail.subject
    assert_equal [ "one@example.com" ], mail.to
    assert_match "2 × T-Shirt", mail.text_part.body.to_s
    assert_match "30,00 €", mail.text_part.body.to_s
  end
end
