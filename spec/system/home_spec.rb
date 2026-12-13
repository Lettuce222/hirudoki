require "rails_helper"

RSpec.describe "トップページ", type: :system do
  viewports = [ [ "PC", 1280, 900 ], [ "スマートフォン", 390, 844 ] ]

  viewports.each do |name, width, height|
    it "#{name}でログインリンクを一つだけ表示し、横はみ出しやaxeの違反がない" do
      resize_viewport(width, height)
      visit root_path

      aggregate_failures "トップページの表示" do
        expect(page).to have_css("h1", text: "ひるどき")
        expect(page).to have_link("ログイン", href: new_user_session_path, count: 1)
        expect(page.evaluate_script("document.documentElement.scrollWidth <= window.innerWidth")).to be(true)
        expect(page).to be_axe_clean.according_to(:wcag2a, :wcag2aa, :wcag21a, :wcag21aa, :wcag22aa)
      end
    end
  end

  [ 640, 641, 720, 721 ].each do |width|
    it "幅#{width}pxで登録状況に応じた案内を表示し、利用者登録とログインを同じ幅で配置する" do
      resize_viewport(width, 900)
      visit root_path

      actions = find(".home-actions")
      registration = actions.find(".home-action", text: "未登録の方")
      login = actions.find(".home-action", text: "登録済みの方")
      first = registration.find_link("利用者登録", href: new_registration_invitation_path).native.rect
      second = login.find_link("ログイン", href: new_user_session_path).native.rect

      aggregate_failures "利用者登録とログインの配置" do
        expect(first.width).to eq(second.width)
        if width <= 640
          expect(first.width).to eq(actions.native.rect.width)
        else
          expect(first.width).to be < actions.native.rect.width
        end

        if width <= 720
          expect(second.x).to eq(first.x)
          expect(second.y).to be >= first.y + first.height
        else
          expect(second.y).to eq(first.y)
          expect(second.x).to be >= first.x + first.width
        end
      end
    end
  end
end
