require "rails_helper"

RSpec.describe RegistrationsController, type: :request do
  let(:details) { attributes_for(:user).except(:email) }

  context "有効な確認リンクを使う場合" do
    let(:registration_invitation) { RegistrationInvitation.create!(email: "hana@example.org", sent_at: Time.utc(2028, 2, 28)) }
    let(:token) { registration_invitation.signed_link }

    it "登録画面をキャッシュに残さず、確認リンクを参照元として送信させない" do
      get new_registration_path(token:)

      expect(response.headers.fetch("Cache-Control").split(/,\s*/)).to include("no-store")
      expect(response.headers.fetch("Referrer-Policy")).to eq("no-referrer")
    end

    it "フォームで別のメールアドレスを指定しても確認済みのアドレスで登録する" do
      get new_registration_path(token:)
      expect(response.body).to include(registration_invitation.email)

      expect { post registration_path, params: { token:, user: details.merge(email: "other@example.org") } }.to change(User, :count).by(1)
      follow_redirect!
      expect(response.body).to include("マイページ", registration_invitation.email, details.fetch(:name))
    end

    it "電話番号の入力エラーを修正すると同じリンクで登録できる" do
      post registration_path, params: { token:, user: details.merge(phone: "") }
      expect(response).to have_http_status(:unprocessable_content)

      expect { post registration_path, params: { token:, user: details } }.to change(User, :count).by(1)
    end

    it "登録に使ったリンクを再利用できない" do
      expect { post registration_path, params: { token:, user: details } }.to change(User, :count).by(1)

      expect { post registration_path, params: { token:, user: details } }.not_to change(User, :count)
    end
  end

  it "トークンが欠けていると確認メールの再申請を案内する" do
    get new_registration_path
    expect(response).to redirect_to(new_registration_invitation_path)

    expect { post registration_path, params: { user: details } }.not_to change(User, :count)
    expect(response).to redirect_to(new_registration_invitation_path)
    follow_redirect!
    expect(response.body).to include("確認メールを再度お申し込みください")
  end

  it "無効な確認リンクでは登録できない" do
    expect { post registration_path, params: { token: "invalid", user: details } }.not_to change(User, :count)
    expect(response).to redirect_to(new_registration_invitation_path)
  end
end
