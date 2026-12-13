require "rails_helper"
require_relative "../support/concurrent_writes"

RSpec.describe RecurringOrderGeneration do
  let(:served_on) { Date.new(2028, 2, 29) }

  it "当日から14日先までの生成を受け付け、前日と15日先の生成を拒否する" do
    travel_to(Time.zone.local(2028, 2, 29, 9)) do
      aggregate_failures "生成対象日の範囲" do
        expect(described_class.new(served_on:).generate).to be(true)
        expect(described_class.new(served_on: served_on + 14).generate).to be(true)
        expect(described_class.new(served_on: served_on + 15).generate).to be(false)
        expect(described_class.new(served_on: served_on - 1).generate).to be(false)
      end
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
      menu = create(:daily_menu, served_on:, bento:, capacity: 1)
      create(:order, daily_menu: menu)
      setting = create(:recurring_order_setting, quantity: 2)
      create(:recurring_order_setting, active: false)
      create(:recurring_order_setting, weekday: 3)

      generation = described_class.new(served_on:)
      expect(generation.generate).to be(true)
      generated = generation.orders.sole
      aggregate_failures "生成した定期注文" do
        expect(generated).to have_attributes(user: setting.user, daily_menu: menu, recurring_order_setting: setting,
          recurring_served_on: served_on, unit_price: 500, unit_discount: 50, total_amount: 972, quantity: 2,
          delivery_area: setting.delivery_area, delivery_address: setting.delivery_address)
        expect(generation.skips).to be_empty
        expect(menu.remaining_quantity).to eq(0)
      end
      bento.update!(price: 700)
      setting.update!(quantity: 1, delivery_address: "別の住所", active: false)
      expect(generated.reload).to have_attributes(unit_price: 500, quantity: 2, total_amount: 972,
        delivery_address: "駅前一丁目3番地")
    end
  end

  it "販売中の献立がない設定、配達エリアが無効な設定、同日上限を超える設定を理由付きでスキップする" do
    travel_to(Time.utc(2028, 2, 28)) do
      create(:daily_menu, served_on:, bento: create(:bento, bento_type: "和食"))
      other_menu = create(:daily_menu, served_on:, bento: create(:bento, bento_type: "ヘルシー"))
      create(:daily_menu, served_on:, bento: create(:bento, bento_type: "洋食", on_sale: false))
      sold_out_type = create(:recurring_order_setting, bento_type: "洋食")
      area = create(:delivery_area)
      inactive_area = create(:recurring_order_setting, delivery_area: area)
      area.update!(active: false)
      excessive_quantity = create(:recurring_order_setting, quantity: 2)
      create(:order, user: excessive_quantity.user, daily_menu: other_menu, quantity: 2)

      generation = described_class.new(served_on:)
      expect(generation.generate).to be(true)
      aggregate_failures "生成できなかった設定" do
        expect(generation.orders).to be_empty
        expect(generation.skips.map { |skip| [ skip.user_name, skip.reason ] }).to match_array([
          [ sold_out_type.user.name, "販売中の献立がありません。" ],
          [ inactive_area.user.name, "この配達エリアは受付を終了しました。" ],
          [ excessive_quantity.user.name, "同じ提供日には合計3個まで注文できます。" ]
        ])
      end
    end
  end

  context "キャンセル済みの定期注文がある場合" do
    let!(:menu) { create(:daily_menu, served_on:) }
    let!(:setting) { create(:recurring_order_setting) }
    let(:order) { setting.orders.sole }

    around { |example| travel_to(Time.utc(2028, 2, 28)) { example.run } }

    before do
      described_class.new(served_on:).generate
      order.cancelled!
    end

    it "設定のタイプが変わっても同じ日の注文を再生成しない" do
      create(:daily_menu, served_on:, bento: create(:bento, bento_type: "洋食"))
      setting.update!(bento_type: "洋食")
      generation = described_class.new(served_on:)

      expect { generation.generate }.not_to change(Order, :count)
      expect(generation.skips.sole.reason).to eq("この対象日は生成済みです。")
    end

    it "注文が参照する献立の提供日は変更できない" do
      expect(menu.update(served_on: served_on + 1)).to be(false)
    end

    it "別の献立でも同じ設定と提供日の重複をDBで拒否する" do
      other_menu = create(:daily_menu, served_on:, bento: create(:bento, bento_type: "洋食"))
      expect do
        Order.insert_all!([ order.attributes.except("id").merge("daily_menu_id" => other_menu.id) ])
      end.to raise_error(ActiveRecord::RecordNotUnique)
    end
  end

  context "定期注文の生成が競合する場合" do
    include ConcurrentWrites
    self.use_transactional_tests = false

    let(:served_on) { Date.new(2028, 2, 29) }
    let!(:menu) { create(:daily_menu, served_on:, bento: create(:bento, bento_type: "和食")) }
    let!(:other_menu) { create(:daily_menu, served_on:, bento: create(:bento, bento_type: "洋食")) }
    let!(:setting) { create(:recurring_order_setting, quantity: 2) }

    after do
      Order.where(user: setting.user).delete_all
      setting.destroy!
      setting.user.destroy!
      setting.delivery_area.destroy!
      [ menu, other_menu ].each do |record|
        record.destroy!
        record.bento.destroy!
      end
    end

    it "別々の接続から同じ日に生成しても同じ設定の注文は1件だけになる" do
      travel_to(Time.utc(2028, 2, 28)) do
        first = RecurringOrderGeneration.new(served_on:)
        second = RecurringOrderGeneration.new(served_on:)
        race(-> { first.generate }) { second.generate }

        aggregate_failures do
          expect(setting.orders.count).to eq(1)
          expect(first.orders.size).to eq(1)
          expect(second.skips.sole.reason).to eq("この対象日は生成済みです。")
        end
      end
    end

    it "手動注文と生成が競合しても同じ利用者の同日上限を超えない" do
      travel_to(Time.utc(2028, 2, 28)) do
        generation = RecurringOrderGeneration.new(served_on:)
        race(-> { create(:order, daily_menu: other_menu, user: setting.user, delivery_area: setting.delivery_area, quantity: 2) }) { generation.generate }

        aggregate_failures do
          expect(setting.user.orders.sum(:quantity)).to eq(2)
          expect(generation.skips.sole.reason).to eq("同じ提供日には合計3個まで注文できます。")
        end
      end
    end
  end
end
