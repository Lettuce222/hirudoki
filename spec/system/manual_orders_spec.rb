require "rails_helper"

RSpec.describe "手動注文", type: :system do
  include Warden::Test::Helpers

  after { Warden.test_reset! }

  [ [ "PC", 1280, 900 ], [ "スマートフォン", 390, 844 ] ].each do |device, width, height|
    it "#{device}で注文手続き中に販売が終了したら、理由を確認して一覧に戻れる" do
      travel_to Time.zone.local(2028, 2, 29, 9)
      menu = create(:daily_menu, served_on: Date.new(2028, 2, 29))
      area = create(:delivery_area, name: "駅前")
      login_as(create(:user), scope: :user)
      resize_viewport(width, height)
      visit new_daily_menu_order_path(menu)
      select area.name, from: "配達エリア"
      fill_in "配達先住所", with: "駅前一丁目3番地"

      menu.bento.update!(on_sale: false)
      click_button "注文確定"
      expect(page).to have_text("お弁当の販売が終了したため、注文できませんでした。")
      expect(page).to have_no_button("注文確定")
      expect(page).to be_axe_clean.according_to(:wcag2a, :wcag2aa, :wcag21aa, :wcag22aa)
      click_link "献立一覧に戻る"
      expect(page).to have_current_path(daily_menus_path)
      expect(page).to have_text("条件に合う献立はありません。")
    end

    it "#{device}で献立を選んで注文し、マイページで数量・金額・配達先を確認できる" do
      travel_to(Time.utc(2028, 2, 28)) do
        menu = create(:daily_menu, served_on: Date.new(2028, 2, 29), capacity: 3)
        area = create(:delivery_area, name: "駅前")
        create(:delivery_area, name: "受付休止", active: false)
        login_as(create(:user), scope: :user)
        resize_viewport(width, height)
        visit daily_menus_path
        expect(page).to have_css("tbody tr td:last-child a.btn-white", text: "注文手続き")
        contrast = be_axe_clean.within("a.menu-order-action").checking_only("color-contrast").audit(page)
        expect(contrast.results.passes.map(&:id)).to include(:"color-contrast")
        click_link "注文手続き", href: new_daily_menu_order_path(menu)
        expect(page).to have_current_path(new_daily_menu_order_path(menu))
        expect(page).to have_field("配達先住所", with: "")
        expect(page).to have_select("配達エリア", selected: "選択してください")
        expect(page).to have_no_select("配達エリア", with_options: [ "受付休止" ])
        select "2個（税込1,404円）", from: "個数"
        select area.name, from: "配達エリア"
        fill_in "配達先住所", with: "駅前一丁目3番地"
        expect(page).to be_axe_clean.according_to(:wcag2a, :wcag2aa, :wcag21aa, :wcag22aa)
        click_button "注文確定"
        expect(page).to have_current_path(profile_path)
        expect(page).to have_text("注文済")
        expect(page).to have_text("2個")
        expect(page).to have_text("1,404円")
        expect(page).to have_text("駅前一丁目3番地")
        visit new_daily_menu_order_path(menu)
        expect(page).to have_field("配達先住所", with: "駅前一丁目3番地")
        expect(page).to have_select("配達エリア", selected: area.name)
        visit daily_menus_path
        expect(page).to have_css("td", text: "1個")
      end
    end
  end
end
