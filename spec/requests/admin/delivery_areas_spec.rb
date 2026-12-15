require "rails_helper"

RSpec.describe Admin::DeliveryAreasController, type: :request do
  include Devise::Test::IntegrationHelpers

  let(:delivery_area_attributes) { { name: "本町", postal_code: "0012345" } }

  context "未ログインの場合" do
    it "配達エリアを登録できない" do
      expect { post admin_delivery_areas_path, params: { delivery_area: delivery_area_attributes } }.not_to change(DeliveryArea, :count)
      expect(response).to redirect_to(new_administrator_session_path)
    end
  end

  context "管理者としてログイン済みの場合" do
    before { sign_in create(:administrator) }

    it "郵便番号の入力エラーを修正すると配達エリアを登録できる" do
      post admin_delivery_areas_path, params: { delivery_area: delivery_area_attributes.merge(postal_code: "abc") }
      expect(response).to have_http_status(:unprocessable_content)
      expect(response.body).to include("郵便番号")
      expect { post admin_delivery_areas_path, params: { delivery_area: delivery_area_attributes } }
        .to change { DeliveryArea.where(postal_code: "0012345").count }.by(1)
    end

    it "登録済みの郵便番号で配達エリアを追加しようとすると入力エラーを表示する" do
      create(:delivery_area, **delivery_area_attributes)

      expect { post admin_delivery_areas_path, params: { delivery_area: delivery_area_attributes } }
        .not_to change(DeliveryArea, :count)
      expect(response).to have_http_status(:unprocessable_content)
      expect(response.body).to include("郵便番号は登録済みです")
    end

    it "別の配達エリアの郵便番号に変更しようとすると元の番号を保ち、入力エラーを表示する" do
      create(:delivery_area, **delivery_area_attributes)
      delivery_area = create(:delivery_area)

      expect { patch admin_delivery_area_path(delivery_area), params: { delivery_area: delivery_area_attributes } }
        .not_to change { delivery_area.reload.postal_code }
      expect(response).to have_http_status(:unprocessable_content)
      expect(response.body).to include("郵便番号は登録済みです")
    end

    it "未参照の配達エリアを削除できる" do
      delivery_area = create(:delivery_area)
      expect { delete admin_delivery_area_path(delivery_area) }.to change(DeliveryArea, :count).by(-1)
    end

    it "キャンセル済み注文が参照する配達エリアは削除できない" do
      delivery_area = create(:delivery_area)
      daily_menu = create(:daily_menu, served_on: Date.new(2028, 2, 29))
      travel_to(Time.utc(2028, 2, 28)) do
        create(:order, daily_menu:, delivery_area:).cancelled!
      end

      expect { delete admin_delivery_area_path(delivery_area) }.not_to change(DeliveryArea, :count)
      expect(response).to redirect_to(admin_delivery_areas_path)
      follow_redirect!
      expect(response.body).to include("注文履歴に使われているため、この配達エリアは削除できません。", "「有効」のチェックを外してください。")
    end

    it "定期注文設定が参照する配達エリアは削除できない" do
      delivery_area = create(:delivery_area)
      create(:recurring_order_setting, delivery_area:)

      expect { delete admin_delivery_area_path(delivery_area) }.not_to change(DeliveryArea, :count)
      expect(response).to redirect_to(admin_delivery_areas_path)
      follow_redirect!
      expect(response.body).to include("定期注文設定に使われているため、この配達エリアは削除できません。", "「有効」のチェックを外してください。")
    end
  end
end
