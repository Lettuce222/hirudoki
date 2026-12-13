require "rails_helper"

RSpec.describe "利用者の注文履歴と評価", type: :system do
  include Warden::Test::Helpers

  let(:user) { create(:user) }
  let(:delivery_area) { create(:delivery_area) }
  let(:served_on) { Date.new(2028, 2, 29) }
  let(:daily_menu) { create(:daily_menu, served_on:, capacity: 3) }
  let(:recurring_order_setting) { create(:recurring_order_setting, user:, delivery_area:) }
  let(:tags) { %i[wcag2a wcag2aa wcag21a wcag21aa wcag22aa] }

  around { |example| travel_to(Time.zone.local(2028, 2, 29, 9), &example) }

  before { login_as(user, scope: :user) }
  after { Warden.test_reset! }

  [ [ "PC", 1280, 900 ], [ "スマートフォン", 390, 844 ] ].each do |device, width, height|
    it "#{device}で定期注文の個数を変更してからキャンセルすると、変更後の個数分が残数に戻る" do
      order = create(:order, user:, daily_menu:, delivery_area:, recurring_order_setting:)
      resize_viewport(width, height)
      visit profile_path
      click_link daily_menu.bento.name, href: order_path(order)
      expect(page).to have_current_path(order_path(order))
      expect(page).to have_text("定期")
      expect(page).to have_text(served_on.iso8601)
      expect(page).to have_text("注文済")
      expect(page).to have_text("1個")
      expect(page).to have_text("税込648円")
      expect(page).to have_text("#{delivery_area.name} #{order.delivery_address}")
      expect(page.evaluate_script("document.documentElement.scrollWidth")).to be <= width
      expect(page).to be_axe_clean.according_to(*tags)

      click_link "個数変更"
      select "2個（税込1,296円）", from: "変更後の個数"
      click_button "保存"
      expect(page).to have_current_path(order_path(order))
      expect(page).to have_text("個数を変更しました。")
      expect(page).to have_text("税込1,296円")

      accept_confirm("この注文をキャンセルしますか？") { click_button "注文キャンセル" }
      expect(page).to have_current_path(order_path(order))
      expect(page).to have_text("キャンセル済")
      expect(page).to have_no_link("個数変更")
      expect(page).to have_no_button("注文キャンセル")
      visit daily_menus_path
      expect(page).to have_css("tbody td", text: "3個", exact_text: true)
    end

    it "#{device}でキャンセル確認を閉じると、注文済みのまま操作を続けられる" do
      order = create(:order, user:, daily_menu:, delivery_area:, recurring_order_setting:)
      resize_viewport(width, height)
      visit order_path(order)

      dismiss_confirm("この注文をキャンセルしますか？") { click_button "注文キャンセル" }

      expect(page).to have_current_path(order_path(order))
      expect(page).to have_text("注文済")
      expect(page).to have_no_text("キャンセル済")
      expect(page).to have_button("注文キャンセル")
    end

    it "#{device}で受取済みの注文に投稿した評価が次回提供分の弁当詳細にも反映される" do
      File.open(Rails.root.join("app/assets/images/salmon-bento.jpg")) do |photo|
        daily_menu.bento.image.attach(io: photo, filename: "salmon-bento.jpg", content_type: "image/jpeg")
      end
      travel_to Time.zone.local(2028, 2, 28, 9)
      earlier_daily_menu = create(:daily_menu, bento: daily_menu.bento, served_on: served_on.yesterday)
      earlier_order = create(:order, daily_menu: earlier_daily_menu)
      earlier_order.received!
      earlier_order.create_review!(rating: 4, comment: "また注文したいです。")
      travel_to Time.zone.local(2028, 2, 29, 9)
      order = create(:order, user:, daily_menu:)
      travel 3.hours
      order.received!
      resize_viewport(width, height)
      visit profile_path
      click_link daily_menu.bento.name, href: order_path(order)
      click_link "評価投稿"
      expect(page).to have_css(".review-menu img[alt='日替わり弁当']")
      expect(page).to have_text(served_on.iso8601)
      expect(page).to have_no_text("平均評価")
      select "5点", from: "評価"
      fill_in "コメント（任意）", with: "おいしかったです。"
      expect(page.evaluate_script("document.documentElement.scrollWidth")).to be <= width
      expect(page).to be_axe_clean.according_to(*tags)
      click_button "評価投稿"
      expect(page).to have_text("評価を投稿しました。")
      expect(page).to have_no_link("評価投稿")

      click_link "弁当の評価を見る", href: bento_path(daily_menu.bento, anchor: "reviews")
      expect(page).to have_text("平均評価 4.5")
      expect(page).to have_text("おいしかったです。")
      expect(page).to have_text("また注文したいです。")
      expect(page).to be_axe_clean.according_to(*tags)

      create(:daily_menu, bento: daily_menu.bento, served_on: served_on.tomorrow)
      within("nav[aria-label='パンくず']") { click_link "献立一覧" }
      expect(page).to have_current_path(daily_menus_path)
      within("tbody") { click_link daily_menu.bento.name }
      expect(page).to have_text("平均評価 4.5")
      expect(page).to have_text("おいしかったです。")
    end
  end
end
