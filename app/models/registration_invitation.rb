class RegistrationInvitation < ApplicationRecord
  RESEND_INTERVAL = 1.minute
  LINK_LIFETIME = 30.minutes

  belongs_to :user, optional: true
  scope :pending, -> { where(user_id: nil) }

  normalizes :email, with: ->(value) { value.strip.downcase }
  validates :email, presence: true, format: { with: Devise.email_regexp }, length: { maximum: 254 }
  generates_token_for(:registration, expires_in: LINK_LIFETIME) { sent_at&.utc }

  def self.deliver_to(address)
    candidate_registration_invitation = new(email: address)
    return nil unless candidate_registration_invitation.valid?
    return candidate_registration_invitation if User.exists?(email: candidate_registration_invitation.email)

    transaction do
      # 初回の申請が重なっても、再送時と同じ行をロックする。
      insert_all([ { email: candidate_registration_invitation.email } ], unique_by: :email)
      registration_invitation = lock.find_by!(email: candidate_registration_invitation.email)
      unless registration_invitation.user_id? || registration_invitation.sent_at&.after?(RESEND_INTERVAL.ago)
        registration_invitation.update!(sent_at: Time.current)
        RegistrationMailer.confirmation(registration_invitation).deliver_now
      end
      registration_invitation
    end
  end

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
