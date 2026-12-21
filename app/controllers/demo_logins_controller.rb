# "Ohne Konto ausprobieren": as an employee, each tap makes someone new with a
# made-up name. As the administrator, everyone shares the one seeded account.
class DemoLoginsController < ApplicationController
  allow_unauthenticated_access
  before_action -> { head :not_found unless Rails.configuration.x.demo_logins }
  rate_limit to: 10, within: 3.minutes, with: -> { redirect_to new_session_path, alert: "Bitte versuch es gleich noch einmal." }

  def create
    remember_shop_page
    terminate_session if authenticated?
    user = params[:role] == "admin" ? User.find_by!(admin: true) : User.create_demo_person!
    start_new_session_for user

    redirect_to after_authentication_url, notice: "Du bist jetzt #{user.name}."
  end
end
