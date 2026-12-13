class DailyMenus::OrdersController < ApplicationController
  before_action :no_store
  before_action :require_user

  include DailyMenuScoped

  before_action :set_delivery_areas

  def new
    previous_order = current_user.orders.desc_by_created_at.first
    @order = current_user.orders.build(quantity: 1, delivery_address: previous_order&.delivery_address,
      delivery_area_id: previous_order&.delivery_area_id)
  end

  def create
    @order = current_user.orders.build(order_params.merge(daily_menu: @daily_menu))
    if @order.confirm
      redirect_to profile_path, notice: "注文を受け付けました。", status: :see_other
    else
      render :new, status: :unprocessable_content
    end
  end

  private

  def order_params
    params.expect(order: [ :quantity, :delivery_address, :delivery_area_id ])
  end

  def set_delivery_areas
    @delivery_areas = DeliveryArea.active.asc_by_postal_code
  end
end
