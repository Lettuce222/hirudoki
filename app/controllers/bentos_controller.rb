class BentosController < ApplicationController
  before_action :require_user

  def show
    @bento = Bento.where(on_sale: true).find(params.expect(:id))
    @reviews = @bento.reviews.desc_by_created_at.load
    @filters = filter_params
    if params[:order_id].present?
      @order = current_user.orders.received.where(daily_menu: @bento.daily_menus).find_by(id: params.expect(:order_id))
    end
  end

  private

  def filter_params
    params.permit(:served_on, :bento_type, :page)
  end
end
