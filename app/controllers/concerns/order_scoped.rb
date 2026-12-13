module OrderScoped
  extend ActiveSupport::Concern

  included do
    before_action :set_order
  end

  private

  def set_order
    @order = current_user.orders.find(params.expect(:order_id))
  end
end
