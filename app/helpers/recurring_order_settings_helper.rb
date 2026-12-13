module RecurringOrderSettingsHelper
  def weekday_name(weekday)
    t("date.day_names").fetch(weekday)
  end

  def weekday_options
    RecurringOrderSetting::WEEKDAYS.map { |weekday| [ weekday_name(weekday), weekday ] }
  end

  def delivery_area_options(delivery_areas)
    delivery_areas.map do |delivery_area|
      name = delivery_area.active? ? delivery_area.name : "#{delivery_area.name}（受付終了）"
      [ name, delivery_area.id ]
    end
  end
end
