require "rails_helper"

RSpec.describe RecurringOrderSettingsController, type: :request do
  include Devise::Test::IntegrationHelpers

  let(:user) { create(:user) }
  let(:delivery_area) { create(:delivery_area) }
  let(:recurring_order_setting_attributes) do
    { weekday: 2, bento_type: "和食", quantity: 2, delivery_area_id: delivery_area.id,
      delivery_address: "駅前一丁目3番地", active: true }
  end

  context "未ログインの場合" do
    it "定期注文設定の一覧を表示できない" do
      get recurring_order_settings_path

      expect(response).to redirect_to(new_user_session_path)
    end

    it "定期注文設定を登録できない" do
      expect do
        post recurring_order_settings_path, params: { recurring_order_setting: recurring_order_setting_attributes }
      end.not_to change(RecurringOrderSetting, :count)
      expect(response).to redirect_to(new_user_session_path)
    end
  end

  context "利用者としてログイン済みの場合" do
    before { sign_in user }

    it "登録画面では平日の曜日と受付中の配達エリアだけを選べる" do
      active_delivery_area = create(:delivery_area, name: "駅前")
      create(:delivery_area, name: "休止エリア", active: false)

      get new_recurring_order_setting_path

      document = Capybara.string(response.body)
      expect(document).to have_select("曜日", options: %w[曜日を選択 月曜日 火曜日 水曜日 木曜日 金曜日])
      expect(document).to have_select("配達エリア", options: [ "配達エリアを選択", active_delivery_area.name ])
    end

    it "リクエストに別の利用者を指定しても自分の定期注文設定を登録する" do
      post recurring_order_settings_path,
        params: { recurring_order_setting: recurring_order_setting_attributes.merge(user_id: create(:user).id) }

      expect(response).to redirect_to(recurring_order_settings_path)
      expect(user.recurring_order_settings.sole).to have_attributes(recurring_order_setting_attributes)
    end

    it "他の利用者の定期注文設定の編集画面を表示できない" do
      get edit_recurring_order_setting_path(create(:recurring_order_setting))

      expect(response).to have_http_status(:not_found)
    end

    it "他の利用者の定期注文設定を変更できない" do
      recurring_order_setting = create(:recurring_order_setting)

      patch recurring_order_setting_path(recurring_order_setting), params: { recurring_order_setting: { active: false } }

      expect(response).to have_http_status(:not_found)
      expect(recurring_order_setting.reload).to be_active
    end

    it "同じ曜日の定期注文設定を重複して登録できない" do
      create(:recurring_order_setting, user:, weekday: 2)

      post recurring_order_settings_path, params: { recurring_order_setting: recurring_order_setting_attributes }

      expect(response).to have_http_status(:unprocessable_content)
      expect(response.body).to include("曜日は登録済みです")
    end

    it "登録済みの曜日に変更しようとすると元の曜日を保ち、入力エラーを表示する" do
      create(:recurring_order_setting, user:, weekday: 2)
      recurring_order_setting = create(:recurring_order_setting, user:, weekday: 1)

      expect do
        patch recurring_order_setting_path(recurring_order_setting), params: { recurring_order_setting: { weekday: 2 } }
      end.not_to change { recurring_order_setting.reload.weekday }
      expect(response).to have_http_status(:unprocessable_content)
      expect(response.body).to include("曜日は登録済みです")
    end

    context "選択した配達エリアが送信前に削除された場合" do
      before { delivery_area.destroy! }

      it "定期注文設定を登録せずに配達エリアの選択を促す" do
        expect do
          post recurring_order_settings_path, params: { recurring_order_setting: recurring_order_setting_attributes }
        end.not_to change(RecurringOrderSetting, :count)
        expect(response).to have_http_status(:unprocessable_content)
        expect(response.body).to include("配達エリアを選択してください")
      end

      it "元の配達エリアを変更せずに配達エリアの選択を促す" do
        recurring_order_setting = create(:recurring_order_setting, user:)

        expect do
          patch recurring_order_setting_path(recurring_order_setting),
            params: { recurring_order_setting: recurring_order_setting_attributes }
        end.not_to change { recurring_order_setting.reload.delivery_area_id }
        expect(response).to have_http_status(:unprocessable_content)
        expect(response.body).to include("配達エリアを選択してください")
      end
    end

    it "週末の設定や受付終了した配達エリアを新規登録できない" do
      delivery_area.update!(active: false)

      post recurring_order_settings_path,
        params: { recurring_order_setting: recurring_order_setting_attributes.merge(weekday: 6) }

      expect(response).to have_http_status(:unprocessable_content)
      expect(response.body).to include("曜日", "配達エリアは受付を終了しました。")
      expect(user.recurring_order_settings.reload).to be_empty
    end

    it "受付終了した配達エリアを保持したまま自分の定期注文設定を無効化できる" do
      recurring_order_setting = create(:recurring_order_setting, user:, delivery_area:)
      delivery_area.update!(active: false)

      get edit_recurring_order_setting_path(recurring_order_setting)
      expect(response.body).to include("#{delivery_area.name}（受付終了）")

      patch recurring_order_setting_path(recurring_order_setting), params: { recurring_order_setting: { active: false } }

      expect(response).to redirect_to(recurring_order_settings_path)
      expect(recurring_order_setting.reload).to have_attributes(active: false, delivery_area:)
    end
  end
end
