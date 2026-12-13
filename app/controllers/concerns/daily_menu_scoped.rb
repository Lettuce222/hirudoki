module DailyMenuScoped
  extend ActiveSupport::Concern

  included do
    before_action :set_menu
  end

  private

  def set_menu
    @menu = DailyMenu.find(params.expect(:daily_menu_id))
  end
end
