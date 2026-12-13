class Orders::BaseController < ApplicationController
  before_action :no_store
  before_action :require_user
  before_action :set_order

  private

  def set_order
    @order = current_user.orders.find(params.expect(:order_id))
  end
end
