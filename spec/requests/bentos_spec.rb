require "rails_helper"

RSpec.describe BentosController, type: :request do
  include Devise::Test::IntegrationHelpers

  let(:date) { Date.new(2028, 2, 28) }
  let(:bento) { create(:bento) }
  let(:user) { create(:user) }

  context "未ログインの場合" do
    it "トップに戻る" do
      get bento_path(bento)
      expect(response).to redirect_to(root_path)
    end
  end

  context "ログイン済みの場合" do
    before { sign_in user }

    it "販売を停止した弁当は直接開けない" do
      bento.update!(on_sale: false)
      get bento_path(bento)
      expect(response).to have_http_status(:not_found)
    end

    it "一覧の絞り込み条件とページ番号を保持する" do
      filters = { served_on: "2028-02-29", bento_type: "和食", page: 2 }
      get bento_path(bento, filters)
      expect(Capybara.string(response.body)).to have_link("献立一覧", href: daily_menus_path(filters))
    end

    it "他の利用者の注文や別の弁当の注文を戻り先に指定できない" do
      travel_to Time.zone.local(2028, 2, 28, 9)
      menu = create(:daily_menu, bento:, served_on: date)
      other_menu = create(:daily_menu, served_on: date.tomorrow)
      [ create(:order, daily_menu: menu), create(:order, user:, daily_menu: other_menu) ].each do |order|
        order.received!
        get bento_path(bento, order_id: order.id)
        document = Capybara.string(response.body)
        expect(document).to have_no_link("注文詳細")
        expect(document).to have_link("献立一覧", href: daily_menus_path)
      end
    end

    it "全提供日の受付終了後も同じ利用者の別注文への投稿を新しい順に表示する" do
      travel_to Time.zone.local(2028, 2, 28, 9)
      [ 5, 1 ].each_with_index do |rating, offset|
        menu = create(:daily_menu, bento:, served_on: date + offset)
        order = create(:order, user:, daily_menu: menu)
        order.received!
        order.create_review!(rating:, comment: "#{offset + 1}回目")
      end
      travel 2.days

      get bento_path(bento)

      expect(response).to have_http_status(:ok)
      document = Capybara.string(response.body)
      expect(document).to have_text("平均評価 3.0")
      expect(document.all("ul[aria-label='投稿された評価'] li").map(&:text)).to match([ /2回目/, /1回目/ ])
      expect(document).to have_no_link("注文手続き")
      expect(document).to have_no_text("残り")
    end
  end
end
