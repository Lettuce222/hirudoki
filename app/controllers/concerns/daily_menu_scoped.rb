module DailyMenuScoped
  extend ActiveSupport::Concern

  included do
    before_action :set_daily_menu
  end

  private

  def set_daily_menu
    @daily_menu = DailyMenu.find(params.expect(:daily_menu_id))
  end
end
