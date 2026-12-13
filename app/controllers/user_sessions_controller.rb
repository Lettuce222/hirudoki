class UserSessionsController < Devise::SessionsController
  private

  def signed_in_root_path(_user)
    daily_menus_path
  end
end
