class StoreOrderStatusKeys < ActiveRecord::Migration[8.1]
  def change
    remove_check_constraint :orders, "status IN ('注文済', '受取済', 'キャンセル済')", name: "orders_valid_status"

    reversible do |dir|
      dir.up do
        execute <<~SQL
          UPDATE orders SET status = CASE status
            WHEN '注文済' THEN 'ordered'
            WHEN '受取済' THEN 'received'
            WHEN 'キャンセル済' THEN 'cancelled'
          END
        SQL
      end

      dir.down do
        execute <<~SQL
          UPDATE orders SET status = CASE status
            WHEN 'ordered' THEN '注文済'
            WHEN 'received' THEN '受取済'
            WHEN 'cancelled' THEN 'キャンセル済'
          END
        SQL
      end
    end

    change_column_default :orders, :status, from: "注文済", to: "ordered"
    change_column_comment :orders, :status,
      from: "注文済・受取済・キャンセル済。キャンセル済の注文は残数と同日注文数の集計から除外する",
      to: "注文状態のキー。cancelled の注文は残数と同日注文数の集計から除外する"
    add_check_constraint :orders, "status IN ('ordered', 'received', 'cancelled')", name: "orders_valid_status"
  end
end
