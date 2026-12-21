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
      assert_redirected_to admin_orders_url
      follow_redirect!
      assert_select ".demo-bar", /Du bist Administrator/
      assert_select ".admin-link", /Verwaltung/
    end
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
