class PasswordsMailer < ApplicationMailer
  def reset(user)
    @user = user
    mail subject: "Neues Passwort für den Nordfunk-Shop", to: user.email_address
  end
end
