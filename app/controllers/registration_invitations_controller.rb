class RegistrationInvitationsController < ApplicationController
  skip_before_action :authenticate_user!

  rate_limit to: 12, within: 1.hour, only: :create, with: -> {
    @error = "しばらく時間をおいてから、もう一度お試しください。"
    render :new, status: :too_many_requests
  }

  def new; end

  def create
    @registration_invitation = RegistrationInvitation.deliver_to(params[:email].to_s)

    if @registration_invitation.errors.empty?
      session[:registration_email] = @registration_invitation.email
      redirect_to registration_invitation_path, status: :see_other
    elsif @registration_invitation.errors.of_kind?(:base, :delivery_failed)
      render :new, status: :service_unavailable
    else
      render :new, status: :unprocessable_content
    end
  end

  def show
    @email = session[:registration_email]
    redirect_to new_registration_invitation_path unless @email
  end
end
