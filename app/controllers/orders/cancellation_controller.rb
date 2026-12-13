class Orders::CancellationController < Orders::BaseController
  def create
    if @order.cancel
      redirect_to @order, notice: "注文をキャンセルしました。", status: :see_other
    else
      redirect_to @order, alert: @order.errors.full_messages.to_sentence, status: :see_other
    end
  end
end
