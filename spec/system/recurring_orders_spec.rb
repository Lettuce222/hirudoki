require "rails_helper"

RSpec.describe "定期注文の設定と生成", type: :system do
  include Warden::Test::Helpers

  let(:user) { create(:user) }
  let(:area) { create(:delivery_area, name: "駅前") }
  let(:served_on) { Date.new(2028, 2, 29) }
  let(:accessibility_tags) { %i[wcag2a wcag2aa wcag21a wcag21aa wcag22aa] }

  around { |example| travel_to(Time.zone.local(2028, 2, 28, 9), &example) }
  after { Warden.test_reset! }

  [ [ "PC", 1280, 900 ], [ "スマートフォン", 390, 844 ] ].each do |device, width, height|
    it "#{device}で利用者が保存した設定から管理者が定期注文を生成すると、利用者の注文履歴に個数と配達先が反映される" do
      create(:daily_menu, served_on:)
      # 生成結果のスキップ一覧もaxeで確認する。
      create(:recurring_order_setting, delivery_area: area, bento_type: "洋食")
      resize_viewport(width, height)
      login_as(user, scope: :user)
      visit daily_menus_path
      click_link "定期注文設定"
      click_link "定期設定登録"
      expect(page).to have_current_path(new_recurring_order_setting_path)
      select "火曜日", from: "曜日"
      select "和食", from: "弁当タイプ"
      select "2", from: "個数"
      select area.name, from: "配達エリア"
      fill_in "配達先住所", with: "駅前一丁目3番地"
      aggregate_failures "定期注文の入力フォーム" do
        expect(page.evaluate_script("document.documentElement.scrollWidth")).to be <= width
        expect(page).to be_axe_clean.according_to(*accessibility_tags)
      end
      click_button "保存"
      expect(page).to have_current_path(recurring_order_settings_path)
      aggregate_failures "保存した定期注文設定" do
        expect(page).to have_css("thead tr", text: "曜日 弁当タイプ 個数 配達先 状態")
        expect(page).to have_css("tbody tr", text: "火曜日 和食 2個 駅前 駅前一丁目3番地 有効", normalize_ws: true)
        expect(page.evaluate_script("document.documentElement.scrollWidth")).to be <= width
        expect(page).to be_axe_clean.according_to(*accessibility_tags)
      end

      login_as(create(:administrator), scope: :administrator)
      visit admin_root_path
      click_link "定期注文生成"
      fill_in "提供日", with: served_on
      click_button "定期注文生成"
      expect(page).to have_current_path(admin_recurring_order_generations_path)
      expect(page).to have_css("h2", text: "生成結果")
      expect(page).to be_axe_clean.according_to(*accessibility_tags)

      visit profile_path
      within("li", text: "2028-02-29 提供") do
        aggregate_failures "本人の注文履歴" do
          expect(page).to have_text("2028-02-29 提供・2個")
          expect(page).to have_text("駅前 駅前一丁目3番地")
        end
      end
    end

    it "#{device}で有効な定期注文設定を無効にすると、一覧の状態が無効に変わる" do
      create(:recurring_order_setting, user:, delivery_area: area, quantity: 2)
      resize_viewport(width, height)
      login_as(user, scope: :user)
      visit recurring_order_settings_path
      expect(page).to have_css("tbody tr", text: "有効")
      click_link "火曜日", exact: true
      select "無効", from: "設定の状態"
      click_button "保存"

      expect(page).to have_css("tbody tr", text: "火曜日 和食 2個 駅前 駅前一丁目3番地 無効", normalize_ws: true)
    end
  end
end
