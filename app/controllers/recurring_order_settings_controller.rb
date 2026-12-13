class RecurringOrderSettingsController < ApplicationController
  before_action :no_store
  before_action :require_user
  before_action :set_recurring_order_setting, only: %i[edit update]

  def index
    @recurring_order_settings = paginate(current_user.recurring_order_settings.asc_by_weekday.preload(:delivery_area))
  end

  def new
    @recurring_order_setting = current_user.recurring_order_settings.build(quantity: 1)
    show_form
  end

  def create
    @recurring_order_setting = current_user.recurring_order_settings.build(recurring_order_setting_params)
    save_recurring_order_setting
  end

  def edit
    show_form
  end

  def update
    @recurring_order_setting.assign_attributes(recurring_order_setting_params)
    save_recurring_order_setting
  end

  private

  def set_recurring_order_setting
    @recurring_order_setting = current_user.recurring_order_settings.find(params.expect(:id))
  end

  def recurring_order_setting_params
    params.expect(recurring_order_setting: [ :weekday, :bento_type, :quantity, :delivery_area_id, :delivery_address, :active ])
  end

  def save_recurring_order_setting
    if @recurring_order_setting.save
      redirect_to recurring_order_settings_path, notice: "定期注文設定を保存しました。", status: :see_other
    else
      show_form(status: :unprocessable_content)
    end
  rescue ActiveRecord::RecordNotUnique # rubocop:todo Hirudoki/ControllerActiveRecordRescue
    @recurring_order_setting.errors.add(:weekday, :taken)
    show_form(status: :unprocessable_content)
  rescue ActiveRecord::InvalidForeignKey # rubocop:todo Hirudoki/ControllerActiveRecordRescue
    @recurring_order_setting.errors.add(:delivery_area, "を選び直してください。")
    show_form(status: :unprocessable_content)
  end

  def show_form(status: :ok)
    set_delivery_areas
    render :form, status:
  end

  def set_delivery_areas
    @delivery_areas = DeliveryArea.active
      .or(DeliveryArea.where(id: @recurring_order_setting.delivery_area_id_in_database))
      .asc_by_postal_code
  end
end
