module Authentication
  extend ActiveSupport::Concern

  included do
    before_action :require_authentication
    helper_method :authenticated?
  end

  class_methods do
    def allow_unauthenticated_access(**options)
      skip_before_action :require_authentication, **options
    end
  end

  private
    def authenticated?
      resume_session
    end

    def require_authentication
      resume_session || request_authentication
    end

    def resume_session
      Current.session ||= find_session_by_cookie
    end

    def find_session_by_cookie
      Session.find_by(id: cookies.signed[:session_id]) if cookies.signed[:session_id]
    end

    def request_authentication
      session[:return_to_after_authenticating] = request.url
      redirect_to new_session_path
    end

    # A page that asked for the sign-in comes first. Otherwise the administrator starts at the
    # shop's health, and an employee goes back to the shop page they came from.
    def after_authentication_url
      session.delete(:return_to_after_authenticating) ||
        (Current.user.admin? ? admin_health_url : session.delete(:shop_page) || root_url)
    end

    # The start page, the catalog, a product or the cart: any employee may see them, so it is safe to go back.
    SHOP_PAGE = %r{\A/(products(/\d+)?|cart)?\z}

    def remember_shop_page
      url = url_from(request.referer)
      session[:shop_page] = url if url && URI(url).path.match?(SHOP_PAGE)
    end

    def start_new_session_for(user)
      user.sessions.create!.tap do |session|
        Current.session = session
        cookies.signed.permanent[:session_id] = { value: session.id, httponly: true, same_site: :lax }
      end
    end

    def terminate_session
      Current.session.destroy
      cookies.delete(:session_id)
    end
end
