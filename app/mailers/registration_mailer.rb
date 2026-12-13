class RegistrationMailer < ApplicationMailer
  def confirmation(registration_invitation)
    @url = new_registration_url(token: registration_invitation.signed_link)
    mail(to: registration_invitation.email, subject: "ひるどきの利用者登録")
  end
end
