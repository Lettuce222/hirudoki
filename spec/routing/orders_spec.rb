require "rails_helper"

RSpec.describe "注文に紐づくルーティング", type: :routing do
  it "注文キャンセルを注文配下のコントローラに渡す" do
    expect(post: "/orders/42/cancellation").to route_to("orders/cancellation#create", order_id: "42")
  end

  it "評価フォームと投稿を注文配下のコントローラに渡す" do
    expect(get: "/orders/42/review/new").to route_to("orders/reviews#new", order_id: "42")
    expect(post: "/orders/42/review").to route_to("orders/reviews#create", order_id: "42")
  end
end
