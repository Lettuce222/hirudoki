class Orders::CancellationController < ApplicationController
  before_action :no_store
  before_action :require_user

  include OrderScoped

  def create
    if @order.cancel
      redirect_to @order, notice: "注文をキャンセルしました。", status: :see_other
    else
      redirect_to @order, alert: @order.errors.full_messages.to_sentence, status: :see_other
    end
  end
end
