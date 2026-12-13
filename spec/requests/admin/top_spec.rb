require "rails_helper"

RSpec.describe Admin::TopController, type: :request do
  include Devise::Test::IntegrationHelpers

  context "未ログインの場合" do
    it "管理画面を開けない" do
      get admin_root_path
      expect(response).to redirect_to(new_administrator_session_path)
    end
  end

  context "利用者としてログイン済みの場合" do
    before { sign_in create(:user) }

    it "管理画面を開けない" do
      get admin_root_path
      expect(response).to redirect_to(new_administrator_session_path)
    end
  end

  context "管理者としてログイン済みの場合" do
    let(:administrator) { create(:administrator, name: "管理者太郎") }

    before { sign_in administrator }

    it "管理画面のトップをキャッシュに保存させない" do
      get admin_root_path

      expect(response).to have_http_status(:ok)
      expect(response.headers.fetch("Cache-Control").split(/,\s*/)).to include("no-store")
    end

    it "管理画面のトップに管理者名を表示しない" do
      get admin_root_path

      expect(response).to have_http_status(:ok)
      expect(Capybara.string(response.body)).to have_no_text(administrator.name)
    end

    it "献立登録には管理画面のトップから日別献立一覧を経由して進む" do
      get admin_root_path

      document = Capybara.string(response.body)
      expect(document).to have_link("日別献立", href: admin_daily_menus_path)
      expect(document).to have_no_link("献立登録")
    end
  end
end
