class DailyMenus::BaseController < ApplicationController
  before_action :no_store
  before_action :require_user
  before_action :set_menu

  private

  def set_menu
    @menu = DailyMenu.find(params.expect(:daily_menu_id))
  end
end
