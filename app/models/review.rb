class Review < ApplicationRecord
  belongs_to :order

  scope :desc_by_created_at, -> { order(created_at: :desc, id: :desc) }

  validates :order_id, uniqueness: true
  validates :rating, numericality: { only_integer: true, in: 1..5 }
  validate :order_is_reviewable, on: :create

  private

  def order_is_reviewable
    return unless order
    return if order.persisted? && order.reload.received?

    errors.add(:order, "は受取済みの場合だけ評価できます。")
  end
end
