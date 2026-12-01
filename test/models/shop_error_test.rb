require "test_helper"

class ShopErrorTest < ActiveSupport::TestCase
  test "keeps unhandled errors, without addresses or keys" do
    Rails.error.report Encoding::UndefinedConversionError.new("No mail for lena@example.com with key AbCdEfGhIjKlMnOpQrStUv12"), handled: false, source: "test"

    assert_equal "No mail for [E-Mail] with key [Schlüssel]", ShopError.sole.message
  end

  test "leaves handled errors alone" do
    Rails.error.report RuntimeError.new("Fine"), handled: true
    assert_empty ShopError.all
  end
end
