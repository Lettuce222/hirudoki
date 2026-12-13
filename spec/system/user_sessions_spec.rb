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
    it "#{device}で献立一覧からログアウトするとマイページへの再訪時にログイン画面が開く" do
      resize_viewport(width, height)
      visit new_user_session_path
      submit_login(user.password)
      expect(page).to have_current_path(daily_menus_path)

      within("header") do
        click_button "アカウントメニュー"
        click_button "ログアウト"
      end

      expect(page).to have_current_path(root_path)
      expect(page).to have_no_button("アカウントメニュー")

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

    it "#{device}でヘッダーのメニューからマイページを開ける" do
      resize_viewport(width, height)
      visit new_user_session_path
      submit_login(user.password)
      expect(page).to have_current_path(daily_menus_path)

      within("header") do
        click_button "アカウントメニュー"
        click_link "マイページ"
      end

      expect(page).to have_current_path(profile_path)
      expect(page).to have_text(user.name)

      within("main") do
        expect(page).to have_no_button("ログアウト")
      end
    end

    it "#{device}でキーボードを使ってメニューを開閉できる" do
      resize_viewport(width, height)
      visit new_user_session_path
      submit_login(user.password)
      expect(page).to have_current_path(daily_menus_path)

      within("header") do
        expect(page).to have_no_link("マイページ")
        expect(page).to have_no_button("ログアウト")

        find_button("アカウントメニュー").send_keys(:enter)

        expect(page).to have_link("マイページ")
        expect(page).to have_button("ログアウト")
        expect(page).to be_axe_clean.according_to(*accessibility_tags)

        page.send_keys(:tab)
        expect(page).to have_css("a:focus", text: "マイページ")
        page.send_keys(:escape)

        expect(page).to have_css("button:focus", text: "アカウントメニュー")
        expect(page).to have_no_link("マイページ")
        expect(page).to have_no_button("ログアウト")
      end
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
