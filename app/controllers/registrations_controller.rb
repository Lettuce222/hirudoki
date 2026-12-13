class RegistrationsController < ApplicationController
  skip_before_action :authenticate_user!

  before_action :protect_registration_link

  def new
    registration_invitation = RegistrationInvitation.from_link(params[:token])
    return redirect_to_new_registration_invitation unless registration_invitation

    @user = User.new(email: registration_invitation.email)
  end

  def create
    @user = RegistrationInvitation.register!(params[:token], registration_params)
    reset_session
    sign_in(:user, @user)
    redirect_to profile_path, notice: "利用者登録が完了しました。", status: :see_other
  rescue ActiveRecord::RecordInvalid => error # rubocop:todo Hirudoki/ControllerActiveRecordRescue
    @user = error.record
    render :new, status: :unprocessable_content
  rescue ActiveRecord::RecordNotFound, ActiveRecord::RecordNotUnique # rubocop:todo Hirudoki/ControllerActiveRecordRescue
    redirect_to_new_registration_invitation
  end

  private

  def registration_params
    params.expect(user: [ :name, :phone, :password, :password_confirmation ])
  end

  def protect_registration_link
    response.headers["Referrer-Policy"] = "no-referrer"
  end

  def redirect_to_new_registration_invitation
    redirect_to new_registration_invitation_path, alert: "リンクが無効です。確認メールを再度お申し込みください。", status: :see_other
  end
end
