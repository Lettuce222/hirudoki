require "rails_helper"
require_relative "../support/concurrent_writes"

RSpec.describe RecurringOrderGeneration do
  let(:served_on) { Date.new(2028, 2, 29) }

  it "当日から14日先までの生成を受け付け、前日と15日先の生成を拒否する" do
    travel_to(Time.zone.local(2028, 2, 29, 9)) do
      expect(described_class.new(served_on:).generate).to be(true)
      expect(described_class.new(served_on: served_on + 14).generate).to be(true)
      expect(described_class.new(served_on: served_on + 15).generate).to be(false)
      expect(described_class.new(served_on: served_on - 1).generate).to be(false)
    end
  end

  it "当日の生成は日本時間の10時に締め切る" do
    travel_to(Time.zone.local(2028, 2, 29, 9, 59, 59)) do
      expect(described_class.new(served_on:).generate).to be(true)
    end
    travel_to(Time.zone.local(2028, 2, 29, 10)) do
      expect(described_class.new(served_on:).generate).to be(false)
    end
  end

  { "土" => Date.new(2028, 3, 4), "日" => Date.new(2028, 3, 5) }.each do |day, weekend|
    it "対象日が#{day}曜日なら注文を生成しない" do
      travel_to(Time.utc(2028, 2, 28)) do
        expect { described_class.new(served_on: weekend).generate }.not_to change(Order, :count)
      end
    end
  end

  it "有効な同曜日の設定から上限を超えて生成し、注文時の単価と割引を保持する" do
    travel_to(Time.utc(2028, 2, 28)) do
      bento = create(:bento, bento_type: "和食", price: 500)
      daily_menu = create(:daily_menu, served_on:, bento:, capacity: 1)
      create(:order, daily_menu:)
      recurring_order_setting = create(:recurring_order_setting, quantity: 2)
      create(:recurring_order_setting, active: false)
      create(:recurring_order_setting, weekday: 3)

      recurring_order_generation = described_class.new(served_on:)
      expect(recurring_order_generation.generate).to be(true)
      generated = recurring_order_generation.orders.sole
      expect(generated).to have_attributes(user: recurring_order_setting.user, daily_menu:, recurring_order_setting:,
        recurring_served_on: served_on, unit_price: 500, unit_discount: 50, total_amount: 972, quantity: 2,
        delivery_area: recurring_order_setting.delivery_area, delivery_address: recurring_order_setting.delivery_address)
      expect(recurring_order_generation.skips).to be_empty
      expect(daily_menu.remaining_quantity).to eq(0)
      bento.update!(price: 700)
      recurring_order_setting.update!(quantity: 1, delivery_address: "別の住所", active: false)
      expect(generated.reload).to have_attributes(unit_price: 500, quantity: 2, total_amount: 972,
        delivery_address: "駅前一丁目3番地")
    end
  end

  it "販売中の献立がない設定、配達エリアが無効な設定、同日上限を超える設定を理由付きでスキップする" do
    travel_to(Time.utc(2028, 2, 28)) do
      create(:daily_menu, served_on:, bento: create(:bento, bento_type: "和食"))
      other_daily_menu = create(:daily_menu, served_on:, bento: create(:bento, bento_type: "ヘルシー"))
      create(:daily_menu, served_on:, bento: create(:bento, bento_type: "洋食", on_sale: false))
      sold_out_type = create(:recurring_order_setting, bento_type: "洋食")
      delivery_area = create(:delivery_area)
      recurring_order_setting_with_inactive_delivery_area = create(:recurring_order_setting, delivery_area:)
      delivery_area.update!(active: false)
      excessive_quantity = create(:recurring_order_setting, quantity: 2)
      create(:order, user: excessive_quantity.user, daily_menu: other_daily_menu, quantity: 2)

      recurring_order_generation = described_class.new(served_on:)
      expect(recurring_order_generation.generate).to be(true)
      expect(recurring_order_generation.orders).to be_empty
      expect(recurring_order_generation.skips.map { |skip| [ skip.user_name, skip.reason ] }).to match_array([
        [ sold_out_type.user.name, "販売中の献立がありません。" ],
        [ recurring_order_setting_with_inactive_delivery_area.user.name, "この配達エリアは受付を終了しました。" ],
        [ excessive_quantity.user.name, "同じ提供日には合計3個まで注文できます。" ]
      ])
    end
  end

  context "キャンセル済みの定期注文がある場合" do
    let!(:daily_menu) { create(:daily_menu, served_on:) }
    let!(:recurring_order_setting) { create(:recurring_order_setting) }
    let(:order) { recurring_order_setting.orders.sole }

    around { |example| travel_to(Time.utc(2028, 2, 28)) { example.run } }

    before do
      described_class.new(served_on:).generate
      order.cancelled!
    end

    it "設定のタイプが変わっても同じ日の注文を再生成しない" do
      create(:daily_menu, served_on:, bento: create(:bento, bento_type: "洋食"))
      recurring_order_setting.update!(bento_type: "洋食")
      recurring_order_generation = described_class.new(served_on:)

      expect { recurring_order_generation.generate }.not_to change(Order, :count)
      expect(recurring_order_generation.skips.sole.reason).to eq("この対象日は生成済みです。")
    end

    it "注文が参照する献立の提供日は変更できない" do
      expect(daily_menu.update(served_on: served_on + 1)).to be(false)
    end

    it "別の献立でも同じ設定と提供日の重複をDBで拒否する" do
      other_daily_menu = create(:daily_menu, served_on:, bento: create(:bento, bento_type: "洋食"))
      expect do
        Order.insert_all!([ order.attributes.except("id").merge("daily_menu_id" => other_daily_menu.id) ])
      end.to raise_error(ActiveRecord::RecordNotUnique)
    end
  end

  context "定期注文の生成が競合する場合" do
    include ConcurrentWrites
    self.use_transactional_tests = false

    let(:served_on) { Date.new(2028, 2, 29) }
    let!(:daily_menu) { create(:daily_menu, served_on:, bento: create(:bento, bento_type: "和食")) }
    let!(:other_daily_menu) { create(:daily_menu, served_on:, bento: create(:bento, bento_type: "洋食")) }
    let!(:recurring_order_setting) { create(:recurring_order_setting, quantity: 2) }

    after do
      Order.where(user: recurring_order_setting.user).delete_all
      recurring_order_setting.destroy!
      recurring_order_setting.user.destroy!
      recurring_order_setting.delivery_area.destroy!
      [ daily_menu, other_daily_menu ].each do |record|
        record.destroy!
        record.bento.destroy!
      end
    end

    it "別々の接続から同じ日に生成しても同じ設定の注文は1件だけになる" do
      travel_to(Time.utc(2028, 2, 28)) do
        first = RecurringOrderGeneration.new(served_on:)
        second = RecurringOrderGeneration.new(served_on:)
        race(-> { first.generate }) { second.generate }

        expect(recurring_order_setting.orders.count).to eq(1)
        expect(first.orders.size).to eq(1)
        expect(second.skips.sole.reason).to eq("この対象日は生成済みです。")
      end
    end

    it "手動注文と生成が競合しても同じ利用者の同日上限を超えない" do
      travel_to(Time.utc(2028, 2, 28)) do
        recurring_order_generation = RecurringOrderGeneration.new(served_on:)
        manual_order = -> {
          create(:order, daily_menu: other_daily_menu, user: recurring_order_setting.user,
            delivery_area: recurring_order_setting.delivery_area, quantity: 2)
        }
        race(manual_order) { recurring_order_generation.generate }

        expect(recurring_order_setting.user.orders.sum(:quantity)).to eq(2)
        expect(recurring_order_generation.skips.sole.reason).to eq("同じ提供日には合計3個まで注文できます。")
      end
    end
  end
end
