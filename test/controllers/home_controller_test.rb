require "test_helper"

class HomeControllerTest < ActionDispatch::IntegrationTest
  test "the start page shows the devices with the biggest savings" do
    products(:phone).update!(list_price: 599)
    get root_path

    assert_select "h1", "Mitarbeiter-Shop"
    assert_equal [ "Fairphone 6" ], css_select(".card h3").map(&:text)
    assert_select ".saving", "−150,00 €"
  end

  test "the admin's header is marked, and what only the admin sees" do
    sign_in_as users(:one)
    get root_path
    assert_select "body.admin", 0
    assert_select ".admin-link", 0

    sign_in_as users(:admin)
    get product_path(products(:phone))
    assert_select "body.admin .admin-link", "Verwaltung"
    assert_select ".admin-only .admin-label", "Nur für die Verwaltung"
  end
end
