class Admin::SessionsController < Devise::SessionsController
  private

  def signed_in_root_path(_administrator)
    admin_root_path
  end

  def after_sign_out_path_for(_scope)
    new_administrator_session_path
  end
end
