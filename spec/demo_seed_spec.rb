require "rails_helper"

RSpec.describe "動作確認用のシード" do
  let(:first_day) { Date.new(2028, 2, 28) }
  let(:days) { first_day..first_day + 14 }

  around do |example|
    travel_to(first_day.in_time_zone) { example.run }
  end

  before do
    stub_const("ENV", ENV.to_h.except("SEED_ADMIN_EMAIL", "SEED_ADMIN_PASSWORD", "SEED_USER_EMAIL", "SEED_USER_PASSWORD"))
  end

  it "管理者のシードを再実行してもアカウントは重複せず、パスワードは暗号化して保存する" do
    stub_const("ENV", ENV.to_h.merge("SEED_ADMIN_EMAIL" => "admin@example.test", "SEED_ADMIN_PASSWORD" => "before-change"))
    expect { Rails.application.load_seed }.to change(Administrator, :count).by(1)
    administrator = Administrator.find_by!(email: "admin@example.test")
    expect(administrator.encrypted_password).not_to eq("before-change")

    ENV["SEED_ADMIN_PASSWORD"] = "after-change"
    expect { Rails.application.load_seed }.not_to change(Administrator, :count)
  end

  it "弁当8種類と配達エリア3件を用意し、確認期間の各日に4タイプの献立を販売する" do
    load Rails.root.join("db/seeds/demo.rb")

    offered_types = DailyMenu.on_sale.pluck(:served_on, "bentos.bento_type").group_by(&:first)
    aggregate_failures do
      expect(offered_types.keys.sort).to eq(days.to_a)
      expect(offered_types.values.map { |rows| rows.map(&:last).sort }.uniq).to eq([ Bento::BENTO_TYPES.sort ])
      expect(DailyMenu.distinct.count(:bento_id)).to eq(8)
      expect(DeliveryArea.active.count).to eq(3)
    end
  end

  it "再実行しても開発用アカウントと平日の設定を保ち、画像付きの献立が重複しない" do
    2.times { load Rails.root.join("db/seeds/demo.rb") }

    administrator = Administrator.find_by!(email: "demo-admin@example.test")
    user = User.find_by!(email: "demo-user@example.test")
    aggregate_failures do
      expect(administrator.valid_password?("hirudoki-local-admin")).to be(true)
      expect(user.valid_password?("hirudoki-local-user")).to be(true)
      expect(user.recurring_order_settings.active.asc_by_weekday.pluck(:weekday)).to eq([ 1, 2, 3, 4, 5 ])
      expect(DailyMenu.count).to eq(days.count * Bento::BENTO_TYPES.size)
      expect(Bento.with_attached_image.all).to all(have_attributes(image: be_attached))
    end
  end

  context "確認用の弁当が既にある場合" do
    let(:existing_image) { Rails.root.join("app/assets/images/salmon-bento.jpg").binread }
    let(:bento_with_image) { create(:bento, name: "デミグラスハンバーグ弁当", bento_type: "洋食") }
    let!(:bento_without_image) { create(:bento, name: "麻婆茄子弁当", bento_type: "中華") }

    before do
      bento_with_image.image.attach(io: StringIO.new(existing_image), filename: "existing.jpg", content_type: "image/jpeg")
    end

    it "既にある写真を使い続け、写真のない弁当に確認用写真を添付する" do
      2.times { load Rails.root.join("db/seeds/demo.rb") }

      aggregate_failures do
        expect(bento_with_image.reload.image.filename.to_s).to eq("existing.jpg")
        expect(bento_with_image.image.download).to eq(existing_image)
        expect(bento_without_image.reload.image.filename.to_s).to eq("mapo-eggplant.jpg")
      end
    end
  end

  context "既存のアカウントやデータと重なる場合" do
    let!(:administrator) { create(:administrator, email: "demo-admin@example.test") }
    let!(:existing_area) { create(:delivery_area, postal_code: "1000005", active: false) }
    let!(:existing_menu) do
      create(:daily_menu, served_on: first_day, bento: create(:bento, on_sale: false), capacity: 3)
    end

    it "既存データを保ち、空いている日付とタイプを補う" do
      expect { load Rails.root.join("db/seeds/demo.rb") }.to output(/#{first_day}: 和食/).to_stderr

      aggregate_failures do
        expect(administrator.reload.valid_password?(administrator.password)).to be(true)
        expect(existing_area.reload).not_to be_active
        expect(existing_menu.reload.capacity).to eq(3)
        expect(existing_menu.bento).not_to be_on_sale
        expect(DailyMenu.where(served_on: first_day).count).to eq(4)
        expect(RecurringOrderSetting.pluck(:delivery_area_id).uniq).not_to include(existing_area.id)
      end
    end
  end
end
