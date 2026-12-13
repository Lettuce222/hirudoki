require "rails_helper"

RSpec.describe Bento, type: :model do
  it "4種類からタイプを選び、0円の弁当も販売中で登録できる" do
    %w[和食 洋食 中華 ヘルシー].each do |bento_type|
      bento = create(:bento, bento_type:, price: 0)
      expect(bento).to be_on_sale
    end
  end

  it "名前・タイプ・税抜価格・表示順が必要で、未定義のタイプや負の価格を拒む" do
    expect(build(:bento, name: "")).not_to be_valid
    expect(build(:bento, bento_type: "その他")).not_to be_valid
    expect(build(:bento, price: -1)).not_to be_valid
    expect(build(:bento, display_order: nil)).not_to be_valid
  end

  it "提供日をまたいで全投稿の点数を平均し、同名の別の弁当は除く" do
    travel_to Time.zone.local(2028, 2, 28, 9)
    bento = create(:bento)
    date = Date.new(2028, 2, 28)
    first = create(:daily_menu, bento:, served_on: date)
    second = create(:daily_menu, bento:, served_on: date.tomorrow)
    other = create(:daily_menu, bento: create(:bento, name: bento.name), served_on: date + 2)
    expect(bento.average_rating).to be_nil

    reviews = [ [ first, 5 ], [ first, 3 ], [ second, 1 ], [ other, 5 ] ].map do |daily_menu, rating|
      order = create(:order, daily_menu:)
      order.received!
      order.create_review!(rating:)
    end

    expect(bento.reviews).to contain_exactly(*reviews.first(3))
    expect(bento.average_rating).to eq(3)
  end
end
