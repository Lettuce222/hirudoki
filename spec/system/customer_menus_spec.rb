require "rails_helper"

RSpec.describe "利用者の献立閲覧", type: :system do
  include Warden::Test::Helpers

  let(:user) { create(:user) }
  let(:date) { Date.new(2028, 2, 29) }
  let(:salmon) { create(:bento, name: "焼き鮭のり弁当", bento_type: "和食", description: "焼き鮭と玉子焼きです。", price: 650, display_order: 1) }
  let(:pasta) { create(:bento, name: "パスタ弁当", bento_type: "洋食", price: 720, display_order: 2) }
  let(:accessibility_tags) { %i[wcag2a wcag2aa wcag21a wcag21aa wcag22aa] }

  before do
    travel_to Time.zone.local(2028, 2, 28, 10)
    File.open(Rails.root.join("app/assets/images/salmon-bento.jpg")) do |file|
      salmon.image.attach(io: file, filename: "salmon.jpg", content_type: "image/jpeg")
    end
    create(:daily_menu, bento: salmon, served_on: date, capacity: 19)
    create(:daily_menu, bento: pasta, served_on: date, capacity: 0)
    create(:daily_menu, bento: salmon, served_on: date.tomorrow, capacity: 4)
    create(:daily_menu, bento: salmon, served_on: date.yesterday)
    create(:daily_menu, bento: pasta, served_on: date + 14)
    login_as(user, scope: :user)
  end

  after { Warden.test_reset! }

  [ [ "PC", 1280, 900 ], [ "スマートフォン", 390, 844 ] ].each do |device, width, height|
    it "#{device}でマイページから開いた献立一覧に写真と画像のない弁当の代替表示がある" do
      resize_viewport(width, height)
      visit profile_path
      click_link "献立一覧"
      expect(page).to have_table("献立一覧")
      expect(page).to have_css("tbody tr", count: 3)
      expect(page).to have_text("売り切れ")
      expect(page).to have_no_text("受付期間外")
      expect(page).to have_css("tbody img", count: 2)
      expect(page).to have_css("[aria-label='お弁当箱のイラスト']", count: 1)
      expect(page.evaluate_script("document.documentElement.scrollWidth")).to be <= width
      expect(page).to be_axe_clean.according_to(*accessibility_tags)
    end

    it "#{device}で弁当詳細と評価欄を確認して一覧に戻ると、提供日と弁当タイプの絞り込みが残る" do
      resize_viewport(width, height)
      visit daily_menus_path
      fill_in "提供日", with: date
      select "和食", from: "弁当タイプ"
      click_button "絞り込み"
      expect(page).to have_css("tbody tr", count: 1)
      within("tbody") { click_link "焼き鮭のり弁当" }
      expect(page).to have_text("焼き鮭と玉子焼きです。")
      expect(page).to have_text("650円（税抜）")
      expect(page).to have_current_path(bento_path(salmon), ignore_query: true)
      expect(page).to have_no_text("残り")
      expect(page).to have_no_link("注文手続き")
      expect(page).to have_text("まだ評価はありません。")
      expect(page).to be_axe_clean.according_to(*accessibility_tags)
      within("nav[aria-label='パンくず']") { click_link "献立一覧" }
      expect(page).to have_field("提供日", with: date.iso8601)
      expect(page).to have_select("弁当タイプ", selected: "和食")
      expect(page).to have_css("tbody tr", count: 1)
    end
  end
end
