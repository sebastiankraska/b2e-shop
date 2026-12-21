require "test_helper"

class DemoLoginsTest < ActionDispatch::IntegrationTest
  setup { Rails.application.load_seed }

  test "each demo employee is someone new, with a made-up name" do
    with_demo_logins do
      2.times do
        assert_difference("User.count") { post demo_login_path }
        assert_redirected_to root_path
      end

      assert_includes User::Demo::NAMES, User.last.name
      assert_not_equal User.last(2).first, User.last
    end
  end

  test "one tap switches between an employee and the administrator" do
    with_demo_logins do
      post demo_login_path
      get root_path
      assert_select ".demo-bar", /Du bist #{User.last.name}/

      post demo_login_path(role: "admin")
      assert_redirected_to admin_health_url
      follow_redirect!
      assert_select ".demo-bar", /Du bist Administrator/
      assert_select ".admin-link", /Verwaltung/
    end
  end

  test "an employee lands back on the page they signed in from" do
    with_demo_logins do
      product = Product.first
      post demo_login_path, headers: { "Referer" => product_url(product) }
      assert_redirected_to product_url(product)

      post demo_login_path, headers: { "Referer" => admin_health_url }
      assert_redirected_to root_path
    end
  end

  test "the sign-in page remembers the shop page it came from" do
    get new_session_path, headers: { "Referer" => cart_url }
    post session_path, params: { email_address: users(:one).email_address, password: "password" }
    assert_redirected_to cart_url
  end

  test "the demo signs in with one tap, without a password" do
    with_demo_logins do
      get new_session_path
      assert_select ".demo-logins"
      assert_select "input[type=password]", 0
    end
  end

  test "without the setting there are no demo logins" do
    get new_session_path
    assert_select ".demo-logins", 0
    assert_select "input[type=password]"

    post demo_login_path
    assert_response :not_found
  end

  test "guests see the links to the intro page, the demo and the code" do
    with_demo_logins do
      Rails.configuration.x.links = { "Worum es geht" => "https://intro.test", "KI-Demo" => "https://demo.test" }
      get new_session_path

      assert_select ".demo-bar", text: /nicht angemeldet/
      assert_select "nav.links a", 2
      assert_select "nav.links a[href='https://intro.test']", "Worum es geht"
      assert_select "nav.links a.to-intro[href='https://intro.test']"
      assert_select "nav.links a.to-demo[href='https://demo.test']"
    ensure
      Rails.configuration.x.links = {}
    end
  end

  private
    def with_demo_logins
      Rails.configuration.x.demo_logins = true
      yield
    ensure
      Rails.configuration.x.demo_logins = false
    end
end
