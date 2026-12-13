require "rails_helper"

RSpec.describe "管理者ログイン", type: :system do
  let(:administrator) { create(:administrator) }
  let(:accessibility_tags) { %i[wcag2a wcag2aa wcag21a wcag21aa wcag22aa] }

  [ [ "PC", 1280, 900 ], [ "スマートフォン", 390, 844 ] ].each do |device, width, height|
    it "#{device}で利用者と管理者のログイン後の戻り先を別々に保持する" do
      resize_viewport(width, height)
      filtered_daily_menus_path = daily_menus_path(served_on: "2028-02-29")
      visit filtered_daily_menus_path
      expect(page).to have_current_path(new_user_session_path)

      visit admin_orders_path(page: 2)
      expect(page).to have_current_path(new_administrator_session_path)
      expect(page).to have_css("[role='alert']", text: "管理者としてログインしてください。")
      submit_login(administrator)
      expect(page).to have_current_path(admin_orders_path(page: 2))

      visit new_user_session_path
      submit_login(create(:user))
      expect(page).to have_current_path(filtered_daily_menus_path)
    end

    it "#{device}で管理画面にログインし、ログアウト後に再訪すると管理者ログインに戻る" do
      resize_viewport(width, height)
      visit "/admin"
      expect(page).to have_css("h1", text: "管理者ログイン")
      expect(page).to be_axe_clean.according_to(*accessibility_tags)
      submit_login(administrator)
      expect(page).to have_css("h1", text: "管理画面")
      expect(page).to be_axe_clean.according_to(*accessibility_tags)
      click_button "ログアウト"
      expect(page).to have_css("h1", text: "管理者ログイン")
      expect(page).to have_text("ログアウトしました。")
      visit "/admin"
      expect(page).to have_css("h1", text: "管理者ログイン")
    end
  end

  it "シードを再実行しても管理者は作成時のパスワードでログインできる" do
    stub_const("ENV", ENV.to_h.merge("SEED_ADMIN_EMAIL" => "ADMIN@example.test", "SEED_ADMIN_PASSWORD" => "before-change", "SEED_ADMIN_NAME" => "管理担当"))
    Rails.application.load_seed
    ENV["SEED_ADMIN_PASSWORD"] = "after-change"
    Rails.application.load_seed

    visit "/admin"
    fill_in "メールアドレス", with: "admin@example.test"
    fill_in "パスワード", with: "before-change"
    click_button "ログイン"

    expect(page).to have_current_path(admin_root_path)
    expect(page).to have_css("h1", text: "管理画面")
  end

  def submit_login(account)
    fill_in "メールアドレス", with: account.email
    fill_in "パスワード", with: account.password
    click_button "ログイン"
  end
end
