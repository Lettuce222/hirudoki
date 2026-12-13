require "rails_helper"

RSpec.describe "利用者向けの日別献立", type: :routing do
  it "注文手続きと注文確定を日別献立配下の注文コントローラに渡す" do
    expect(get: "/daily_menus/42/orders/new").to route_to("daily_menus/orders#new", daily_menu_id: "42")
    expect(post: "/daily_menus/42/orders").to route_to("daily_menus/orders#create", daily_menu_id: "42")
  end

  it "日別献立の詳細にはルーティングしない" do
    expect(get: "/daily_menus/1").not_to be_routable
  end
end
