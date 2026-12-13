class RecurringOrderGeneration
  include ActiveModel::Model
  include ActiveModel::Attributes

  Skip = Data.define(:user_name, :reason)

  attribute :served_on, :date

  attr_reader :orders, :skips

  validates :served_on, presence: true
  validate :served_on_within_order_window

  def generate
    @orders = []
    @skips = []
    return false unless valid?
    return true unless RecurringOrderSetting::WEEKDAYS.cover?(served_on.wday)

    RecurringOrderSetting.active.where(weekday: served_on.wday).find_each do |recurring_order_setting|
      generate_for(recurring_order_setting)
    end
    true
  end

  private

  def served_on_within_order_window
    if served_on && !DailyMenu.order_window_open_for?(served_on)
      errors.add(:served_on, "は注文受付期間内の日付を指定してください。")
    end
  end

  def generate_for(recurring_order_setting)
    user = recurring_order_setting.user
    user.with_lock do
      Order.uncached do
        recurring_order_setting.lock!
        next unless recurring_order_setting.active? && recurring_order_setting.weekday == served_on.wday

        if recurring_order_setting.orders.exists?(recurring_served_on: served_on)
          skip(user, "この対象日は生成済みです。")
          next
        end

        daily_menu = DailyMenu.on_sale.with_bento_type(recurring_order_setting.bento_type).find_by(served_on:)
        unless daily_menu
          skip(user, "販売中の献立がありません。")
          next
        end

        order = user.orders.build(daily_menu:, recurring_order_setting:, recurring_served_on: served_on,
          delivery_area: recurring_order_setting.delivery_area,
          delivery_address: recurring_order_setting.delivery_address,
          quantity: recurring_order_setting.quantity)
        if order.confirm
          orders << order
        else
          skip(user, order.errors.full_messages.join("、"))
        end
      end
    end
  end

  def skip(user, reason)
    skips << Skip.new(user_name: user.name, reason:)
  end
end
