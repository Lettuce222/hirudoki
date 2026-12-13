require "rails_helper"

RSpec.describe DailyMenusController, type: :request do
  include Devise::Test::IntegrationHelpers

  let(:user) { create(:user) }

  context "未ログインの場合" do
    it "献立一覧を開くとログイン画面に移る" do
      get daily_menus_path
      expect(response).to redirect_to(new_user_session_path)
    end
  end

  context "利用者としてログイン済みの場合" do
    around { |example| travel_to(Time.zone.local(2028, 2, 29, 9), &example) }
    before { sign_in user }

    it "絞り込みなしで一覧を開くと、提供日やタイプが異なる販売中の献立が表示される" do
      create(:daily_menu, served_on: Date.new(2028, 2, 29), bento: create(:bento, name: "鮭弁当", bento_type: "和食"))
      create(:daily_menu, served_on: Date.new(2028, 3, 1), bento: create(:bento, name: "パスタ弁当", bento_type: "洋食"))

      get daily_menus_path

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("鮭弁当", "パスタ弁当")
    end

    it "提供日と弁当タイプ付きのURLを開くと、両方に一致する献立だけが表示される" do
      served_on = Date.new(2028, 2, 29)
      create(:daily_menu, served_on:, bento: create(:bento, name: "鮭弁当", bento_type: "和食"))
      create(:daily_menu, served_on:, bento: create(:bento, name: "パスタ弁当", bento_type: "洋食"))
      create(:daily_menu, served_on: served_on.tomorrow, bento: create(:bento, name: "さば弁当", bento_type: "和食"))

      get daily_menus_path(served_on:, bento_type: "和食")

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("鮭弁当")
      expect(response.body).not_to include("パスタ弁当", "さば弁当")
    end

    it "受付開始前の献立は提供日と弁当タイプを指定しても一覧に出ない" do
      daily_menu = create(:daily_menu, served_on: Date.new(2028, 3, 15), bento: create(:bento, bento_type: "和食"))

      get daily_menus_path(served_on: daily_menu.served_on, bento_type: "和食")
      expect(response.body).to include("全0件", "条件に合う献立はありません。")
      expect(response.body).not_to include(daily_menu.bento.name)
    end

    it "同じ弁当は共通の詳細と提供日ごとの注文手続きにリンクする" do
      first = create(:daily_menu, served_on: Date.new(2028, 2, 29))
      second = create(:daily_menu, bento: first.bento, served_on: first.served_on.tomorrow)
      get daily_menus_path

      document = Capybara.string(response.body)
      expect(document).to have_link(first.bento.name, href: bento_path(first.bento), count: 2)
      [ first, second ].each do |daily_menu|
        row = document.find("tbody tr", text: daily_menu.served_on.iso8601)
        expect(row).to have_link("注文手続き", href: new_daily_menu_order_path(daily_menu))
      end
    end

    context "受付期間内の献立が20件を超える場合" do
      let(:first_day) { Date.new(2028, 2, 29) }
      let(:salmon) { create(:bento, bento_type: "和食") }

      before do
        pasta = create(:bento, bento_type: "洋食")
        10.times do |offset|
          create(:daily_menu, bento: salmon, served_on: first_day + offset)
          create(:daily_menu, bento: pasta, served_on: first_day + offset)
        end
        create(:daily_menu, bento: salmon, served_on: first_day + 14)
        create(:daily_menu, bento: salmon, served_on: first_day + 15)
      end

      it "受付期間内の献立だけを数え、最初の20件を表示する" do
        get daily_menus_path

        document = Capybara.string(response.body)
        expect(document).to have_css("tbody tr", count: 20)
        expect(document).to have_text("全21件")
        expect(document).to have_link("次へ", href: daily_menus_path(page: 2))
      end

      it "最後のページに残りの献立を表示する" do
        get daily_menus_path, params: { page: 2 }

        document = Capybara.string(response.body)
        expect(document).to have_css("tbody tr", count: 1)
        expect(document).to have_text((first_day + 14).iso8601)
        expect(document).to have_link(salmon.name, href: bento_path(salmon))
        expect(document).to have_no_link("次へ")
      end
    end

    it "弁当タイプに一致する献立がない場合は空の検索結果を表示する" do
      create(:daily_menu, served_on: Date.new(2028, 2, 29), bento: create(:bento, bento_type: "和食"))

      get daily_menus_path, params: { bento_type: "ヘルシー" }

      expect(response.body).to include("条件に合う献立はありません。")
    end

    it "確定した注文の個数を引いた残数が献立一覧に表示される" do
      daily_menu = create(:daily_menu, served_on: Date.new(2028, 2, 29), capacity: 3)
      create(:order, daily_menu:, user:, quantity: 2)
      get daily_menus_path

      expect(Capybara.string(response.body)).to have_css("tbody td", text: "1個", exact_text: true)
    end

    it "販売を停止した弁当は一覧に出ない" do
      bento = create(:bento, name: "非販売のお弁当", on_sale: false)
      create(:daily_menu, bento:, served_on: Date.new(2028, 2, 29))

      get daily_menus_path
      expect(response).to have_http_status(:ok)
      expect(response.body).not_to include(bento.name)
    end
  end
end
