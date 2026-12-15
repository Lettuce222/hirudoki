class RegistrationInvitation < ApplicationRecord
  RESEND_INTERVAL = 1.minute
  LINK_LIFETIME = 30.minutes

  belongs_to :user, optional: true
  scope :pending, -> { where(user_id: nil) }

  normalizes :email, with: ->(value) { value.strip.downcase }
  validates :email, presence: true, format: { with: Devise.email_regexp }, length: { maximum: 254 }
  generates_token_for(:registration, expires_in: LINK_LIFETIME) { sent_at&.utc }

  def self.deliver_to(address)
    registration_invitation = new(email: address)
    return registration_invitation unless registration_invitation.valid?
    return registration_invitation if User.exists?(email: registration_invitation.email)

    persisted_registration_invitation = deliver_confirmation_to(registration_invitation.email)
    return persisted_registration_invitation if persisted_registration_invitation

    registration_invitation.errors.add(:base, :delivery_failed)
    registration_invitation
  end

  def self.deliver_confirmation_to(email)
    transaction(requires_new: true) do
      # 初回の申請が重なっても、再送時と同じ行をロックする。
      insert_all([ { email: } ], unique_by: :email)
      registration_invitation = lock.find_by!(email:)
      next registration_invitation if registration_invitation.user_id? || registration_invitation.sent_at&.after?(RESEND_INTERVAL.ago)

      registration_invitation.update!(sent_at: Time.current)
      begin
        RegistrationMailer.confirmation(registration_invitation).deliver_now
      rescue Net::SMTPError, SocketError, SystemCallError, Timeout::Error, OpenSSL::SSL::SSLError
        raise ActiveRecord::Rollback
      end
      registration_invitation
    end
  end
  private_class_method :deliver_confirmation_to

  def self.from_link(token)
    pending.find_by_token_for(:registration, token) if token.is_a?(String) && token.present?
  end

  def signed_link
    generate_token_for(:registration)
  end

  def self.register!(token, details)
    raise ActiveRecord::RecordNotFound unless token.is_a?(String)

    transaction do
      registration_invitation = pending.lock.find_by_token_for(:registration, token) || raise(ActiveRecord::RecordNotFound)
      user = User.create!(details.merge(email: registration_invitation.email))
      registration_invitation.update!(user:)
      user
    end
  end
end
