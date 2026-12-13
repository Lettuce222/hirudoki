require "rails_helper"

RSpec.describe OrdersController, type: :request do
  include Devise::Test::IntegrationHelpers

  let(:user) { create(:user) }
  let!(:area) { create(:delivery_area) }
  let(:menu) { create(:daily_menu, served_on: Date.new(2028, 2, 29)) }
  let(:attributes) { { quantity: 1, delivery_area_id: area.id, delivery_address: "駅前一丁目" } }
  let(:order) { travel_to(Time.zone.local(2028, 2, 29, 9)) { create(:order, daily_menu: menu, user:) } }
  let(:other_order) { travel_to(Time.zone.local(2028, 2, 29, 9)) { create(:order, daily_menu: menu) } }

  context "未ログインの場合" do
    it "注文できない" do
      expect { post daily_menu_orders_path(menu), params: { order: attributes } }.not_to change(Order, :count)
      expect(response).to redirect_to(root_path)
    end

    it "注文詳細を開けない" do
      get order_path(order)
      expect(response).to redirect_to(root_path)
    end
  end

  context "管理者としてのみログイン済みの場合" do
    before { sign_in create(:administrator) }

    it "注文できない" do
      expect { post daily_menu_orders_path(menu), params: { order: attributes } }.not_to change(Order, :count)
      expect(response).to redirect_to(root_path)
    end
  end

  context "利用者としてログイン済みの場合" do
    before { sign_in user }

    it "利用者と価格はサーバーが決定する" do
      other = create(:user)
      travel_to(Time.utc(2028, 2, 28)) do
        post daily_menu_orders_path(menu), params: { order: attributes.merge(user_id: other.id, total_amount: 1) }
        expect(response).to redirect_to(profile_path)
        expect(user.orders.sole.total_amount).to eq(702)
      end
    end

    it "販売停止後も注文フォームを開けるが、確定時に販売終了のエラーを表示する" do
      travel_to Time.zone.local(2028, 2, 29, 9)
      menu.bento.update!(on_sale: false)

      get new_daily_menu_order_path(menu)
      expect(response).to have_http_status(:ok)
      expect(Capybara.string(response.body)).to have_button("注文確定")

      expect { post daily_menu_orders_path(menu), params: { order: attributes } }.not_to change(Order, :count)
      expect(response).to have_http_status(:unprocessable_content)
      expect(Capybara.string(response.body)).to have_css("[role=alert]", text: "この弁当は販売を終了しました。")
    end

    it "受付開始前の注文フォームを開いただけではエラーを表示しない" do
      travel_to Time.zone.local(2028, 2, 14, 9)
      get new_daily_menu_order_path(menu)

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
        get new_daily_menu_order_path(menu)
        expect(response.body).to include("注文確定")
      end
      travel_to(Time.utc(2028, 2, 29, 1)) do
        expect { post daily_menu_orders_path(menu), params: { order: attributes } }.not_to change(Order, :count)
        expect(response).to have_http_status(:unprocessable_content)
        expect(Capybara.string(response.body)).to have_css("[role=alert]", text: "この献立の注文受付期間外です。")
      end
    end

    it "初回注文では配達先が空で、受付中のエリアだけを選択できる" do
      create(:delivery_area, name: "受付休止", active: false)
      travel_to(Time.utc(2028, 2, 28)) { get new_daily_menu_order_path(menu) }

      document = Capybara.string(response.body)
      expect(document.find_field("配達先住所").value.to_s).to be_empty
      expect(document).to have_select("配達エリア", options: [ "選択してください", area.name ])
      expect(document.find_field("配達エリア").value.to_s).to be_empty
    end

    it "前回の配達先住所と受付中のエリアを注文画面の初期値にする" do
      travel_to(Time.utc(2028, 2, 28)) do
        create(:order, user:, daily_menu: menu, delivery_area: area, delivery_address: "駅前一丁目3番地")
        get new_daily_menu_order_path(menu)
      end

      document = Capybara.string(response.body)
      expect(document).to have_field("配達先住所", with: "駅前一丁目3番地")
      expect(document).to have_select("配達エリア", selected: area.name)
    end

    it "最近キャンセルした注文の住所も引き継ぎ、無効化されたエリアは選び直す" do
      travel_to(Time.utc(2028, 2, 28)) do
        create(:order, user:, daily_menu: menu, delivery_area: area)
        latest = create(:order, user:, daily_menu: menu, delivery_address: "駅前二丁目")
        latest.cancelled!
        latest.delivery_area.update!(active: false)
        get new_daily_menu_order_path(menu)
        expect(response.body).to include("駅前二丁目")
        expect(response.body).not_to include(%(value="#{latest.delivery_area_id}">#{latest.delivery_area.name}))
      end
    end

    it "注文詳細の配達先を表示し、キャッシュさせない" do
      get order_path(order)

      expect(response).to have_http_status(:ok)
      expect(response.body).to include(order.delivery_address)
      expect(response.headers.fetch("Cache-Control").split(/,\s*/)).to include("no-store")
    end

    it "別の利用者の注文を閲覧できない" do
      get order_path(other_order)

      expect(response).to have_http_status(:not_found)
    end

    it "別の利用者の注文を変更できない" do
      patch order_path(other_order), params: { order: { quantity: 2 } }
      expect(response).to have_http_status(:not_found)
      expect(other_order.reload.quantity).to eq(1)
    end

    it "締切前は個数だけを変更し、保存済みの単価で再計算する" do
      started_order = order
      menu.bento.update!(price: 750)

      travel_to(Time.zone.local(2028, 2, 29, 9, 59, 59)) do
        patch order_path(started_order), params: { order: { quantity: 2, delivery_address: "別の住所", unit_price: 750 } }

        expect(response).to redirect_to(order_path(started_order))
        expect(started_order.reload).to have_attributes(quantity: 2, total_amount: 1_404, delivery_address: "駅前一丁目3番地")
      end
    end

    it "入力エラーがあると個数変更画面にエラーを表示する" do
      started_order = order

      travel_to(Time.zone.local(2028, 2, 29, 9)) do
        patch order_path(started_order), params: { order: { quantity: 4 } }

        expect(response).to have_http_status(:unprocessable_content)
        expect(response.body).to include("個数は1〜3個で指定してください")
        expect(started_order.reload.quantity).to eq(1)
      end
    end

    it "締切を迎えると個数を変更できない" do
      started_order = order

      travel_to(Time.zone.local(2028, 2, 29, 10)) do
        patch order_path(started_order), params: { order: { quantity: 2 } }

        expect(response).to have_http_status(:unprocessable_content)
        expect(response.body).to include("この注文は変更・キャンセルできません。")
        expect(started_order.reload.quantity).to eq(1)
      end
    end
  end
end
