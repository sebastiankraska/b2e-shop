require "test_helper"

class AiAccessesControllerTest < ActionDispatch::IntegrationTest
  test "the admin's agent runs the shop, and the page lists every tool it has" do
    sign_in_as users(:admin)
    get ai_access_path

    assert_select "h1", "Den Shop aus deinem KI-Agenten betreiben"
    assert_select ".tool-list dt", ShopServer::TOOLS.size
    assert_select ".tool-list dt:first-of-type", "shop_health"
  end

  test "a new key replaces the old one" do
    sign_in_as users(:admin)
    post ai_access_path

    assert_not_equal "admin-token", users(:admin).reload.mcp_token
  end

  test "in the demo the shared admin keeps its key" do
    Rails.configuration.x.demo_logins = true
    sign_in_as users(:admin)

    get ai_access_path
    assert_select "button", text: "Neuen Schlüssel erzeugen", count: 0

    post ai_access_path
    assert_response :forbidden
    assert_equal "admin-token", users(:admin).reload.mcp_token
  ensure
    Rails.configuration.x.demo_logins = false
  end

  test "employees shop in the browser and get no key" do
    sign_in_as users(:one)
    get ai_access_path

    assert_redirected_to root_path
  end
end
