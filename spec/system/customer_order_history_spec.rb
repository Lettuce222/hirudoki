require "rails_helper"

RSpec.describe "利用者の注文履歴と評価", type: :system do
  include Warden::Test::Helpers

  let(:user) { create(:user) }
  let(:area) { create(:delivery_area) }
  let(:served_on) { Date.new(2028, 2, 29) }
  let(:menu) { create(:daily_menu, served_on:, capacity: 3) }
  let(:setting) { create(:recurring_order_setting, user:, delivery_area: area) }
  let(:tags) { %i[wcag2a wcag2aa wcag21a wcag21aa wcag22aa] }

  around { |example| travel_to(Time.zone.local(2028, 2, 29, 9), &example) }

  before { login_as(user, scope: :user) }
  after { Warden.test_reset! }

  [ [ "PC", 1280, 900 ], [ "スマートフォン", 390, 844 ] ].each do |device, width, height|
    it "#{device}で定期注文の個数を変更してからキャンセルすると、変更後の個数分が残数に戻る" do
      order = create(:order, user:, daily_menu: menu, delivery_area: area, recurring_order_setting: setting)
      resize_viewport(width, height)
      visit profile_path
      click_link menu.bento.name, href: order_path(order)
      expect(page).to have_current_path(order_path(order))
      aggregate_failures "変更前の定期注文" do
        expect(page).to have_text("定期")
        expect(page).to have_text(served_on.iso8601)
        expect(page).to have_text("注文済")
        expect(page).to have_text("1個")
        expect(page).to have_text("税込648円")
        expect(page).to have_text("#{area.name} #{order.delivery_address}")
        expect(page.evaluate_script("document.documentElement.scrollWidth")).to be <= width
        expect(page).to be_axe_clean.according_to(*tags)
      end

      click_link "個数変更"
      select "2個（税込1,296円）", from: "変更後の個数"
      click_button "保存"
      expect(page).to have_current_path(order_path(order))
      aggregate_failures "変更後の合計金額" do
        expect(page).to have_text("個数を変更しました。")
        expect(page).to have_text("税込1,296円")
      end

      accept_confirm("この注文をキャンセルしますか？") { click_button "注文キャンセル" }
      expect(page).to have_current_path(order_path(order))
      expect(page).to have_text("キャンセル済")
      aggregate_failures "キャンセル後の操作" do
        expect(page).to have_no_link("個数変更")
        expect(page).to have_no_button("注文キャンセル")
      end
      visit daily_menu_path(menu)
      expect(page).to have_text("残り3個")
    end

    it "#{device}でキャンセル確認を閉じると、注文済みのまま操作を続けられる" do
      order = create(:order, user:, daily_menu: menu, delivery_area: area, recurring_order_setting: setting)
      resize_viewport(width, height)
      visit order_path(order)

      dismiss_confirm("この注文をキャンセルしますか？") { click_button "注文キャンセル" }

      aggregate_failures "キャンセルを取り消した注文詳細" do
        expect(page).to have_current_path(order_path(order))
        expect(page).to have_text("注文済")
        expect(page).to have_no_text("キャンセル済")
        expect(page).to have_button("注文キャンセル")
      end
    end

    it "#{device}で受取済みの注文の評価を投稿し、献立詳細の平均評価とコメントを確認できる" do
      menu.bento.update!(description: "だし巻き卵を添えたのり弁当です。")
      File.open(Rails.root.join("app/assets/images/salmon-bento.jpg")) do |photo|
        menu.bento.image.attach(io: photo, filename: "salmon-bento.jpg", content_type: "image/jpeg")
      end
      order = create(:order, user:, daily_menu: menu)
      order.received!
      earlier_order = create(:order, daily_menu: menu)
      earlier_order.received!
      earlier_order.create_review!(rating: 4, comment: "また注文したいです。")
      resize_viewport(width, height)
      visit profile_path
      click_link menu.bento.name, href: order_path(order)
      click_link "評価投稿"
      aggregate_failures "評価対象の弁当と投稿前の評価" do
        expect(page).to have_css(".review-menu img[alt='日替わり弁当']")
        expect(page).to have_text("だし巻き卵を添えたのり弁当です。")
        expect(page).to have_text("#{served_on}・和食")
        expect(page).to have_text("650円（税抜）")
        expect(page).to have_text("平均評価 4.0")
        expect(page).to have_text("また注文したいです。")
      end
      select "5点", from: "評価"
      fill_in "コメント（任意）", with: "おいしかったです。"
      aggregate_failures "評価フォーム" do
        expect(page.evaluate_script("document.documentElement.scrollWidth")).to be <= width
        expect(page).to be_axe_clean.according_to(*tags)
      end
      click_button "評価投稿"
      expect(page).to have_text("評価を投稿しました。")
      expect(page).to have_no_link("評価投稿")

      click_link "献立の評価を見る"
      expect(page).to have_text("平均評価 4.5")
      aggregate_failures "評価投稿後の献立詳細" do
        expect(page).to have_text("おいしかったです。")
        expect(page).to have_text("また注文したいです。")
        expect(page).to be_axe_clean.according_to(*tags)
      end
    end
  end
end
