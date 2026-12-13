require "rails_helper"

RSpec.describe UserSessionsController, type: :request do
  it "利用者ログイン画面をキャッシュに保存させない" do
    get new_user_session_path

    expect(response).to have_http_status(:ok)
    expect(response.headers.fetch("Cache-Control").split(/,\s*/)).to include("no-store")
  end

  it "未登録のメールアドレスもパスワード誤りと同じ認証失敗として扱う" do
    post user_session_path, params: { user: { email: "unknown@example.test", password: "sample-password" } }

    expect(request.env.fetch("warden.options").fetch(:message)).to eq(:invalid)
    expect(response).to have_http_status(:unprocessable_content)
    expect(response.body).to include("メールアドレスまたはパスワードが正しくありません。")
  end
end
