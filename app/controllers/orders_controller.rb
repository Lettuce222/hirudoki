class OrdersController < ApplicationController
  before_action :no_store
  before_action :require_user
  before_action :set_order

  def show; end

  def edit
    unless @order.changeable?
      redirect_to @order, alert: "この注文は変更できません。", status: :see_other
    end
  end

  def update
    if @order.change_quantity(quantity_params[:quantity])
      redirect_to @order, notice: "個数を変更しました。", status: :see_other
    else
      render :edit, status: :unprocessable_content
    end
  end

  private

  def quantity_params
    params.expect(order: [ :quantity ])
  end

  def set_order
    @order = current_user.orders.find(params.expect(:id))
  end
end
