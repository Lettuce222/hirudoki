# ADR 0027 注文状態は enum のキーを保存し、表示名は I18n で管理する

- Status: Accepted
- Date: 2026-12-13
- Linear: [LET-69](https://linear.app/lettuce222/issue/LET-69)

## 背景

注文状態の表示名をそのまま保存していたため、「注文済」を「注文済み」に変えるだけで、既存データと列の既定値、CHECK 制約の変更が必要だった。

## 決定

`Order.status` の enum にはキーと同じシンボルを値として指定する。`orders.status` は文字列のまま、`ordered`（既定）、`received`、`cancelled` の3種に制限する。既存の注文は状態を保って変換する。

利用者の注文履歴・詳細と管理者の注文一覧では `order.status_i18n` で表示名を取得する。管理者の状態変更フォームでは `Order.status_i18n(status)` で各選択肢の表示名を取得し、選んだ状態のキーを送信する。どちらも `config/locales/orders.ja.yml` の `orders.statuses` を参照する。

## 影響

表示名は翻訳ファイルだけで変更できる。キーを変える場合はデータ移行が必要になる。今回の移行後は旧版のアプリが状態を読み取れないため、リリース時は旧版からのアクセスを止めて移行する。旧版に戻すときは DB もロールバックする。
