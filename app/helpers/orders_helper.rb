module OrdersHelper
  def order_unavailable_message(menu)
    return "申し訳ありません。お弁当の販売が終了したため、注文できませんでした。" unless menu.bento.on_sale?

    "申し訳ありません。この献立は注文受付期間外のため、注文できませんでした。" unless menu.accepting_orders?
  end

  def order_quantity_options(unit_price:, remaining:, unit_discount: 0)
    (1..[ Order::DAILY_LIMIT, remaining ].min).map do |quantity|
      total = Order.total_for(unit_price:, quantity:, unit_discount:)
      [ "#{quantity}個（税込#{number_with_delimiter(total)}円）", quantity ]
    end
  end
end
