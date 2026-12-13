require "rails_helper"

RSpec.describe RecurringOrderSetting do
  it "利用者ごとに同じ曜日の設定は1件だけ登録できる" do
    recurring_order_setting = create(:recurring_order_setting, weekday: 1)

    expect(build(:recurring_order_setting, user: recurring_order_setting.user, weekday: 1)).not_to be_valid
    expect(build(:recurring_order_setting, user: recurring_order_setting.user, weekday: 5)).to be_valid
    expect do
      RecurringOrderSetting.insert_all!([ recurring_order_setting.attributes.except("id") ])
    end.to raise_error(ActiveRecord::RecordNotUnique)
  end

  it "土日の設定は登録できない" do
    expect(build(:recurring_order_setting, weekday: 0)).not_to be_valid
    expect(build(:recurring_order_setting, weekday: 6)).not_to be_valid
  end

  it "弁当タイプは和食、洋食、中華、ヘルシーに限る" do
    %w[和食 洋食 中華 ヘルシー].each do |type|
      expect(build(:recurring_order_setting, bento_type: type)).to be_valid
    end
    expect(build(:recurring_order_setting, bento_type: "日替わり")).not_to be_valid
  end

  it "個数は1〜3個に限る" do
    expect(build(:recurring_order_setting, quantity: 0)).not_to be_valid
    expect(build(:recurring_order_setting, quantity: 1)).to be_valid
    expect(build(:recurring_order_setting, quantity: 3)).to be_valid
    expect(build(:recurring_order_setting, quantity: 4)).not_to be_valid
  end

  it "配達先住所を必須とする" do
    expect(build(:recurring_order_setting, delivery_address: "")).not_to be_valid
  end

  it "無効なエリアを新たに選択できない" do
    delivery_area = create(:delivery_area, active: false)

    expect(build(:recurring_order_setting, delivery_area:)).not_to be_valid
  end

  it "配達エリアが受付終了しても設定を無効化できる" do
    recurring_order_setting = create(:recurring_order_setting)
    recurring_order_setting.delivery_area.update!(active: false)

    expect(recurring_order_setting.update(active: false)).to be(true)
  end

  it "無効な設定が参照する配達エリアも削除できない" do
    recurring_order_setting = create(:recurring_order_setting, active: false)
    recurring_order_setting.delivery_area.update!(active: false)

    expect(recurring_order_setting.delivery_area.destroy).to be(false)
  end
end
