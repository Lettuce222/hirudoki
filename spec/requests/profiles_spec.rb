require "rails_helper"

RSpec.describe ProfilesController, type: :request do
  include Devise::Test::IntegrationHelpers

  let(:user) { create(:user) }

  context "管理者としてのみログイン済みの場合" do
    before { sign_in create(:administrator) }

    it "マイページを開けない" do
      get profile_path
      expect(response).to redirect_to(root_path)
    end
  end

  context "利用者としてログイン済みの場合" do
    before { sign_in user }

    it "ログインした利用者のマイページをキャッシュに保存させない" do
      get profile_path

      aggregate_failures do
        expect(response).to have_http_status(:ok)
        expect(response.headers.fetch("Cache-Control").split(/,\s*/)).to include("no-store")
      end
    end

    it "別の利用者IDを指定してもログイン中の利用者だけを表示する" do
      other = create(:user)
      get profile_path, params: { id: other.id }
      aggregate_failures do
        expect(response.body).to include(user.email)
        expect(response.body).not_to include(other.email)
      end
    end

    it "別の利用者の注文を表示しない" do
      menu = create(:daily_menu, served_on: Date.new(2028, 2, 29))
      travel_to(Time.utc(2028, 2, 28)) do
        create(:order, daily_menu: menu, delivery_address: "駅前一丁目")
      end

      get profile_path
      aggregate_failures do
        expect(response).to have_http_status(:ok)
        expect(response.body).not_to include("駅前一丁目")
      end
    end
  end
end
