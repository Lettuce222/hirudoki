require "rails_helper"

RSpec.describe "利用者のログインとログアウト", type: :system do
  let!(:user) { create(:user) }
  let(:accessibility_tags) { %i[wcag2a wcag2aa wcag21a wcag21aa wcag22aa] }

  it "ダーク配色でも入力欄が白く、ログイン画面にaxeの違反がない" do
    browser = page.driver.browser
    browser.execute_cdp("Emulation.setEmulatedMedia", features: [ { name: "prefers-color-scheme", value: "dark" } ])
    visit new_user_session_path

    email_background = page.evaluate_script("getComputedStyle(arguments[0]).backgroundColor", find_field("メールアドレス"))
    password_background = page.evaluate_script("getComputedStyle(arguments[0]).backgroundColor", find_field("パスワード"))
    expect([ email_background, password_background ]).to eq([ "rgb(255, 255, 255)", "rgb(255, 255, 255)" ])
    expect(page).to be_axe_clean.according_to(*accessibility_tags)
  ensure
    browser&.execute_cdp("Emulation.setEmulatedMedia", features: [])
  end

  [ [ "PC", 1280, 900 ], [ "スマートフォン", 390, 844 ] ].each do |device, width, height|
    it "#{device}で登録済みの利用者が再ログインし、ログアウト後はマイページを開けない" do
      resize_viewport(width, height)
      visit new_user_session_path
      submit_login(user.password)
      click_link "マイページ"
      expect(page).to have_current_path(profile_path)
      expect(page).to have_text(user.name)

      click_button "ログアウト"
      expect(page).to have_current_path(root_path)

      visit profile_path
      expect(page).to have_current_path(new_user_session_path)
    end

    it "#{device}で未ログイン時に開こうとしたマイページにログイン後に戻る" do
      resize_viewport(width, height)
      visit profile_path
      expect(page).to have_current_path(new_user_session_path)
      expect(page).to have_css("[role='alert']", text: "ログインしてください。")

      submit_login(user.password)
      expect(page).to have_current_path(profile_path)
      expect(page).to have_text(user.name)
    end

    it "#{device}でパスワードを間違えても、正しいパスワードで再試行できる" do
      resize_viewport(width, height)
      visit new_user_session_path
      submit_login("wrong-password")
      expect(page).to have_text("メールアドレスまたはパスワードが正しくありません。")

      submit_login(user.password)
      expect(page).to have_current_path(daily_menus_path)
    end

    it "#{device}でログイン画面の初期表示と認証エラー時にaxeの違反がない" do
      resize_viewport(width, height)
      visit new_user_session_path
      expect(page).to be_axe_clean.according_to(*accessibility_tags)

      submit_login("wrong-password")
      expect(page).to have_css("[role='alert']")
      expect(page).to be_axe_clean.according_to(*accessibility_tags)
    end
  end

  def submit_login(password)
    fill_in "メールアドレス", with: user.email
    fill_in "パスワード", with: password
    click_button "ログイン"
  end
end
