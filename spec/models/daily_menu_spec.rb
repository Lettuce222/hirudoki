require "rails_helper"
require_relative "../support/concurrent_writes"

RSpec.describe DailyMenu, type: :model do
  let(:served_on) { Date.new(2028, 2, 29) }
  let(:salmon) { create(:bento, name: "鮭弁当", bento_type: "和食") }
  let(:saba) { create(:bento, name: "さば弁当", bento_type: "和食") }
  let(:pasta) { create(:bento, name: "パスタ弁当", bento_type: "洋食") }

  it "販売中の献立を指定された提供日・弁当タイプだけで絞り込める" do
    travel_to Time.zone.local(2028, 2, 28, 9)
    salmon_daily_menu = create(:daily_menu, served_on:, bento: salmon)
    next_day_daily_menu = create(:daily_menu, served_on: served_on.tomorrow, bento: salmon)
    western = create(:daily_menu, served_on:, bento: pasta)
    saba.update!(on_sale: false)
    create(:daily_menu, served_on: served_on.yesterday, bento: saba)

    daily_menus = described_class.on_sale
    expect(daily_menus.filtered_by(served_on: "", bento_type: "")).to contain_exactly(salmon_daily_menu, next_day_daily_menu, western)
    expect(daily_menus.filtered_by(served_on:)).to contain_exactly(salmon_daily_menu, western)
    expect(daily_menus.filtered_by(bento_type: "和食")).to contain_exactly(salmon_daily_menu, next_day_daily_menu)
  end

  it "販売中の献立は日本時間で14日先までとし、当日分を10時ちょうどに一覧から外す" do
    create(:daily_menu, served_on: served_on.yesterday, bento: salmon)
    today = create(:daily_menu, served_on:, bento: salmon)
    tomorrow = create(:daily_menu, served_on: served_on.tomorrow, bento: salmon, capacity: 0)
    last_day = create(:daily_menu, served_on: served_on + 14, bento: salmon)
    create(:daily_menu, served_on: served_on + 15, bento: salmon)

    travel_to Time.zone.local(2028, 2, 29, 9, 59, 59)
    expect(described_class.on_sale).to contain_exactly(today, tomorrow, last_day)
    travel 1.second
    expect(described_class.on_sale).to contain_exactly(tomorrow, last_day)
    travel 1.second
    expect(described_class.on_sale).to contain_exactly(tomorrow, last_day)
  end

  it "日本時間の午前0時に、14日先になった献立の受付を開始する" do
    daily_menu = create(:daily_menu, served_on: served_on + 14, bento: salmon)

    travel_to Time.utc(2028, 2, 28, 14, 59, 59)
    expect(described_class.on_sale).to be_empty
    travel 1.second
    expect(described_class.on_sale).to contain_exactly(daily_menu)
  end

  it "提供数上限は0以上の整数に限る" do
    expect(build(:daily_menu, capacity: 0)).to be_valid
    expect(build(:daily_menu, capacity: -1)).not_to be_valid
    expect(build(:daily_menu, capacity: 1.5)).not_to be_valid
  end

  it "提供日と弁当は必須である" do
    expect(build(:daily_menu, served_on: nil)).not_to be_valid
    expect(build(:daily_menu, bento: nil)).not_to be_valid
  end

  it "日付が同じなら弁当もタイプも重複せず、別の日には再び登録できる" do
    create(:daily_menu, served_on:, bento: salmon)
    expect(build(:daily_menu, served_on:, bento: salmon)).not_to be_valid
    expect(build(:daily_menu, served_on:, bento: saba)).not_to be_valid
    expect(build(:daily_menu, served_on:, bento: pasta)).to be_valid
    expect(build(:daily_menu, served_on: served_on.tomorrow, bento: salmon)).to be_valid
  end

  it "同じタイプの別の弁当に差し替えるときは編集中の献立を重複に数えない" do
    daily_menu = create(:daily_menu, served_on:, bento: salmon)

    expect(daily_menu.update(bento: saba)).to be(true)
  end

  it "弁当のタイプ変更を献立へ反映し、同日にタイプが重なる変更を拒む" do
    daily_menu = create(:daily_menu, served_on:, bento: salmon)
    create(:daily_menu, served_on:, bento: pasta)
    expect(salmon.update(bento_type: "洋食")).to be(false)
    salmon.update!(bento_type: "中華")
    expect(daily_menu.reload.bento.bento_type).to eq("中華")
    expect(described_class.column_names).not_to include("category", "bento_type")
    expect(build(:daily_menu, served_on:, bento: saba)).to be_valid
  end

  it "新しい弁当は保存前のタイプで同じ提供日の重複を検証する" do
    create(:daily_menu, served_on:, bento: salmon)
    daily_menu = build(:daily_menu, served_on:, bento: build(:bento, bento_type: "和食"))

    expect(daily_menu).not_to be_valid
    expect(daily_menu.errors[:bento]).to be_present
  end

  it "弁当を読み込んだ後にタイプが変更された場合も現在のタイプで検証する" do
    daily_menu = build(:daily_menu, served_on:, bento: pasta)
    Bento.find(pasta.id).update!(bento_type: "和食")
    create(:daily_menu, served_on:, bento: salmon)
    expect(daily_menu.save).to be(false)
    expect(daily_menu.errors[:bento]).to be_present
  end

  it "読み込み後に削除された弁当は選び直しを促す" do
    daily_menu = build(:daily_menu, served_on:, bento: salmon)
    Bento.find(salmon.id).destroy!

    expect(daily_menu.save).to be(false)
    expect(daily_menu.errors[:bento]).to include("を選び直してください")
  end

  it "先に別の弁当に差し替えられた献立を古い画面から移動しても重複を作らない" do
    daily_menu = create(:daily_menu, served_on:, bento: salmon)
    previous = described_class.find(daily_menu.id)
    daily_menu.update!(bento: pasta)
    another_pasta = create(:bento, bento_type: "洋食")
    create(:daily_menu, bento: another_pasta, served_on: served_on.tomorrow)
    expect(previous.update(served_on: served_on.tomorrow)).to be(false)
    expect(daily_menu.reload.served_on).to eq(served_on)
  end

  context "手動注文がある献立の提供日を変更する場合" do
    let(:daily_menu) { create(:daily_menu, served_on:, bento: salmon) }
    let(:destination) { create(:daily_menu, served_on: served_on.tomorrow, bento: pasta) }
    let(:user) { create(:user) }

    around do |example|
      travel_to(Time.zone.local(2028, 2, 28, 9)) { example.run }
    end

    before { create(:order, daily_menu:, user:, quantity: 2) }

    it "移動先で同じ利用者の注文が合計3個を超える場合は提供日を変えられない" do
      create(:order, daily_menu: destination, user:, quantity: 2)

      expect(daily_menu.update(served_on: destination.served_on)).to be(false)
      expect(daily_menu.errors[:served_on]).to include("の変更先で同じ利用者の注文が合計3個を超えます")
      expect(daily_menu.reload.served_on).to eq(served_on)
    end

    it "キャンセル済みを除いた注文が移動先で合計3個なら提供日を変更できる" do
      create(:order, daily_menu: destination, user:, quantity: 2).cancelled!
      create(:order, daily_menu: destination, user:, quantity: 1)

      expect(daily_menu.update(served_on: destination.served_on)).to be(true)
      expect(user.orders.not_cancelled.served_on(destination.served_on).sum(:quantity)).to eq(3)
    end
  end

  context "提供日の変更と移動先への注文が競合する場合" do
    include ConcurrentWrites
    self.use_transactional_tests = false

    let(:daily_menu) { create(:daily_menu, served_on:, bento: salmon) }
    let(:destination) { create(:daily_menu, served_on: served_on.tomorrow, bento: pasta) }
    let(:user) { create(:user) }
    let(:delivery_area) { create(:delivery_area) }

    around do |example|
      travel_to(Time.zone.local(2028, 2, 28, 9)) { example.run }
    end

    before { create(:order, daily_menu:, user:, delivery_area:, quantity: 2) }

    after do
      Order.where(user:).delete_all
      daily_menu.destroy!
      destination.destroy!
      salmon.destroy!
      pasta.destroy!
      user.destroy!
      delivery_area.destroy!
    end

    it "先行した注文を含めると同日合計が3個を超える献立の移動を拒否する" do
      moved = race(-> { create(:order, daily_menu: destination, user:, delivery_area:, quantity: 2) }) do
        daily_menu.update(served_on: destination.served_on)
      end

      expect(moved).to be(false)
      expect(daily_menu.reload.served_on).to eq(served_on)
    end
  end

  it "献立が参照している弁当は削除できず、非販売には変更できる" do
    create(:daily_menu, served_on:, bento: salmon)
    expect(salmon.destroy).to be(false)
    expect(salmon.update(on_sale: false)).to be(true)
  end

  context "献立を同時に更新する場合" do
    include ConcurrentWrites
    self.use_transactional_tests = false

    let(:served_on) { Date.new(2026, 12, 3) }
    let!(:first_bento) { create(:bento, bento_type: "和食") }
    let!(:second_bento) { create(:bento, bento_type: "和食") }

    after do
      ids = [ first_bento.id, second_bento.id ]
      DailyMenu.where(bento_id: ids).delete_all
      Bento.where(id: ids).delete_all
    end

    it "献立の検証後はトランザクションの終了まで別の接続で弁当を排他ロックできない" do
      daily_menu = build(:daily_menu, served_on:, bento: first_bento)

      locked_bento = race(-> { expect(daily_menu).to be_valid }) do
        Bento.lock("FOR UPDATE SKIP LOCKED").find_by(id: first_bento.id)
      end

      expect(locked_bento).to be_nil
    end

    it "別の弁当でも、同じ日・同じタイプの同時登録は片方だけ保存する" do
      accepted = race(-> { create(:daily_menu, served_on:, bento: first_bento) }) do
        build(:daily_menu, served_on:, bento: second_bento).save
      end
      expect(accepted).to be(false)
      expect(DailyMenu.where(served_on:, bento_id: [ first_bento.id, second_bento.id ]).count).to eq(1)
    end

    it "献立の登録中に、同日の別の弁当を同じタイプに変更できない" do
      second_bento.update!(bento_type: "洋食")
      create(:daily_menu, served_on:, bento: second_bento)
      accepted = race(-> { create(:daily_menu, served_on:, bento: first_bento) }) do
        second_bento.update(bento_type: "和食")
      end
      expect(accepted).to be(false)
      expect(second_bento.reload.bento_type).to eq("洋食")
    end

    it "弁当タイプの変更中に、その変更と重複する献立を保存できない" do
      second_bento.update!(bento_type: "洋食")
      create(:daily_menu, served_on:, bento: second_bento)
      accepted = race(-> { second_bento.update!(bento_type: "和食") }) do
        build(:daily_menu, served_on:, bento: first_bento).save
      end
      expect(accepted).to be(false)
      expect(DailyMenu.exists?(served_on:, bento: first_bento)).to be(false)
    end
  end
end
