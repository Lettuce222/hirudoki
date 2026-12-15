require "rails_helper"
require_relative "../support/concurrent_writes"

RSpec.describe Review, type: :model do
  let(:served_on) { Date.new(2028, 2, 29) }
  let(:daily_menu) { create(:daily_menu, served_on:) }
  let(:order) do
    travel_to(Time.zone.local(2028, 2, 28, 9)) { create(:order, daily_menu:) }
  end

  it "受取済みの注文に1回だけ評価とコメントを投稿できる" do
    order.received!
    review = order.create_review!(rating: 5, comment: "おいしかったです。")

    expect(review.reload).to have_attributes(rating: 5, comment: "おいしかったです。")
    duplicate = described_class.create(order:, rating: 4)
    expect(duplicate).not_to be_persisted
    expect(duplicate.errors.full_messages).to include("注文は評価済みです。")
    expect do
      described_class.insert_all!([ { order_id: order.id, rating: 4 } ])
    end.to raise_error(ActiveRecord::RecordNotUnique)
  end

  it "注文済みとキャンセル済みの注文には評価を投稿できない" do
    %i[ordered cancelled].each do |status|
      order.update!(status:)
      expect(described_class.create(order:, rating: 5)).not_to be_persisted
    end
  end

  it "未保存の注文は受取済みでも評価できない" do
    review = described_class.new(order: build(:order, status: :received), rating: 5)

    expect(review).not_to be_valid
    expect(review.errors[:order]).to include("は受取済みの場合だけ評価できます。")
  end

  it "表示後に注文がキャンセルされた場合は古い注文状態で投稿できない" do
    order.received!
    stale_order = Order.find(order.id)
    order.cancelled!

    expect(described_class.create(order: stale_order, rating: 5)).not_to be_persisted
  end

  it "評価は1から5の整数に限る" do
    order.received!
    [ 0, 6, "3.5", nil ].each do |rating|
      expect(described_class.new(order:, rating:)).not_to be_valid
    end
    expect(described_class.new(order:, rating: 1)).to be_valid
    expect do
      described_class.insert_all!([ { order_id: order.id, rating: 6 } ])
    end.to raise_error(ActiveRecord::StatementInvalid, /reviews_rating_range/)
  end

  context "別の接続から同時に投稿する場合" do
    include ConcurrentWrites
    self.use_transactional_tests = false

    after do
      described_class.where(order:).delete_all
      order.reload.destroy!
      [ order.user, order.delivery_area, daily_menu, daily_menu.bento ].each(&:destroy!)
    end

    it "同じ注文への同時投稿は一意制約で拒み、先に投稿された評価だけを残す" do
      order.received!
      order_id = order.id

      race(-> { order.create_review!(rating: 5) }) do
        expect { described_class.create(order_id:, rating: 3) }.to raise_error(ActiveRecord::RecordNotUnique)
      end

      expect(described_class.where(order_id:).pluck(:rating)).to eq([ 5 ])
    end
  end
end
