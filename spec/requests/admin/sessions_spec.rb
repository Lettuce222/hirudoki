require "rails_helper"

RSpec.describe Admin::SessionsController, type: :request do
  include Devise::Test::IntegrationHelpers

  context "未ログインの場合" do
    it "管理者ログイン画面をキャッシュに保存させない" do
      get new_administrator_session_path

      expect(response).to have_http_status(:ok)
      expect(response.headers.fetch("Cache-Control").split(/,\s*/)).to include("no-store")
    end

    it "戻り先がなければログイン後に管理画面トップに進む" do
      administrator = create(:administrator)
      credentials = { email: administrator.email, password: administrator.password }

      post administrator_session_path, params: { administrator: credentials }

      expect(response).to redirect_to(admin_root_path)
    end

    it "同じメールアドレスでも利用者のパスワードで管理者としてログインできない" do
      user = create(:user, password: "user-password")
      administrator = create(:administrator, email: user.email, password: "admin-password")

      post administrator_session_path, params: { administrator: { email: administrator.email, password: user.password } }

      expect(response).to have_http_status(:unprocessable_content)
    end
  end

  context "利用者と管理者の両方でログイン済みの場合" do
    let(:user) { create(:user) }

    before do
      sign_in user
      sign_in create(:administrator)
    end

    it "管理者からログアウトしても利用者セッションは保たれる" do
      delete destroy_administrator_session_path

      expect(response).to redirect_to(new_administrator_session_path)
      expect(request.env.fetch("warden").user(:user)).to eq(user)
      expect(request.env.fetch("warden").user(:administrator)).to be_nil
    end
  end
end
