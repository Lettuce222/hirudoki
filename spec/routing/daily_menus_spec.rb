require "rails_helper"

RSpec.describe "利用者向けの日別献立", type: :routing do
  it "日別献立の詳細にはルーティングしない" do
    expect(get: "/daily_menus/1").not_to be_routable
  end
end
