require "rails_helper"

RSpec.describe BentosController, type: :request do
  include Devise::Test::IntegrationHelpers

  let(:date) { Date.new(2028, 2, 28) }
  let(:bento) { create(:bento) }
  let(:user) { create(:user) }

  context "未ログインの場合" do
    it "ログイン画面に移る" do
      get bento_path(bento)
      expect(response).to redirect_to(new_user_session_path)
    end
  end

  context "ログイン済みの場合" do
    before { sign_in user }

    it "販売を停止した弁当は直接開けない" do
      bento.update!(on_sale: false)
      get bento_path(bento)
      expect(response).to have_http_status(:not_found)
    end

    it "全提供日の受付終了後も同じ利用者の別注文への投稿を新しい順に表示する" do
      travel_to Time.zone.local(2028, 2, 28, 9)
      [ 5, 1 ].each_with_index do |rating, offset|
        daily_menu = create(:daily_menu, bento:, served_on: date + offset)
        order = create(:order, user:, daily_menu:)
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
