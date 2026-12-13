require "rails_helper"

RSpec.describe DailyMenus::OrdersController, type: :request do
  include Devise::Test::IntegrationHelpers

  let(:user) { create(:user) }
  let!(:delivery_area) { create(:delivery_area) }
  let(:daily_menu) { create(:daily_menu, served_on: Date.new(2028, 2, 29)) }
  let(:attributes) { { quantity: 1, delivery_area_id: delivery_area.id, delivery_address: "駅前一丁目" } }

  context "未ログインの場合" do
    it "献立の存在を確認する前にログイン画面に移る" do
      get new_daily_menu_order_path(-1)
      expect(response).to redirect_to(new_user_session_path)
    end

    it "注文を作成せず、送信先をログイン後の戻り先に保存しない" do
      expect { post daily_menu_orders_path(daily_menu), params: { order: attributes } }.not_to change(Order, :count)
      expect(response).to redirect_to(new_user_session_path)
      expect(session[:user_return_to]).to be_nil
    end
  end

  context "管理者としてのみログイン済みの場合" do
    before { sign_in create(:administrator) }

    it "注文できない" do
      expect { post daily_menu_orders_path(daily_menu), params: { order: attributes } }.not_to change(Order, :count)
      expect(response).to redirect_to(new_user_session_path)
    end
  end

  context "利用者としてログイン済みの場合" do
    before { sign_in user }

    it "配達先を含む注文フォームをキャッシュさせない" do
      get new_daily_menu_order_path(daily_menu)

      expect(response).to have_http_status(:ok)
      expect(response.headers.fetch("Cache-Control").split(/,\s*/)).to include("no-store")
    end

    it "利用者と価格はサーバーが決定する" do
      other = create(:user)
      travel_to(Time.utc(2028, 2, 28)) do
        post daily_menu_orders_path(daily_menu), params: { order: attributes.merge(user_id: other.id, total_amount: 1) }
        expect(response).to redirect_to(profile_path)
        expect(user.orders.sole.total_amount).to eq(702)
      end
    end

    it "販売停止後も注文フォームを開けるが、確定時に販売終了のエラーを表示する" do
      travel_to Time.zone.local(2028, 2, 29, 9)
      daily_menu.bento.update!(on_sale: false)

      get new_daily_menu_order_path(daily_menu)
      expect(response).to have_http_status(:ok)
      expect(Capybara.string(response.body)).to have_button("注文確定")

      expect { post daily_menu_orders_path(daily_menu), params: { order: attributes } }.not_to change(Order, :count)
      expect(response).to have_http_status(:unprocessable_content)
      expect(Capybara.string(response.body)).to have_css("[role=alert]", text: "この弁当は販売を終了しました。")
    end

    it "受付開始前の注文フォームを開いただけではエラーを表示しない" do
      travel_to Time.zone.local(2028, 2, 14, 9)
      get new_daily_menu_order_path(daily_menu)

      expect(response).to have_http_status(:ok)
      document = Capybara.string(response.body)
      expect(document).to have_button("注文確定")
      expect(document).to have_no_css("[role=alert]")
    end

    it "存在しない献立の注文手続きは404を返す" do
      get new_daily_menu_order_path(-1)
      expect(response).to have_http_status(:not_found)
    end

    it "存在しない献立の注文確定は404を返す" do
      post daily_menu_orders_path(-1), params: { order: attributes }
      expect(response).to have_http_status(:not_found)
    end

    it "注文画面を開いた後に締切を迎えたら注文は保存されない" do
      travel_to(Time.utc(2028, 2, 29, 0, 59, 59)) do
        get new_daily_menu_order_path(daily_menu)
        expect(response.body).to include("注文確定")
      end
      travel_to(Time.utc(2028, 2, 29, 1)) do
        expect { post daily_menu_orders_path(daily_menu), params: { order: attributes } }.not_to change(Order, :count)
        expect(response).to have_http_status(:unprocessable_content)
        expect(Capybara.string(response.body)).to have_css("[role=alert]", text: "この献立の注文受付期間外です。")
      end
    end

    it "初回注文では配達先が空で、受付中のエリアだけを選択できる" do
      create(:delivery_area, name: "受付休止", active: false)
      travel_to(Time.utc(2028, 2, 28)) { get new_daily_menu_order_path(daily_menu) }

      document = Capybara.string(response.body)
      expect(document.find_field("配達先住所").value.to_s).to be_empty
      expect(document).to have_select("配達エリア", options: [ "選択してください", delivery_area.name ])
      expect(document.find_field("配達エリア").value.to_s).to be_empty
    end

    it "前回の配達先住所と受付中のエリアを注文画面の初期値にする" do
      travel_to(Time.utc(2028, 2, 28)) do
        create(:order, user:, daily_menu:, delivery_area:, delivery_address: "駅前一丁目3番地")
        get new_daily_menu_order_path(daily_menu)
      end

      document = Capybara.string(response.body)
      expect(document).to have_field("配達先住所", with: "駅前一丁目3番地")
      expect(document).to have_select("配達エリア", selected: delivery_area.name)
    end

    it "最近キャンセルした注文の住所も引き継ぎ、無効化されたエリアは選び直す" do
      travel_to(Time.utc(2028, 2, 28)) do
        create(:order, user:, daily_menu:, delivery_area:)
        latest = create(:order, user:, daily_menu:, delivery_address: "駅前二丁目")
        latest.cancelled!
        latest.delivery_area.update!(active: false)
        get new_daily_menu_order_path(daily_menu)
        expect(response.body).to include("駅前二丁目")
        expect(response.body).not_to include(%(value="#{latest.delivery_area_id}">#{latest.delivery_area.name}))
      end
    end
  end
end
