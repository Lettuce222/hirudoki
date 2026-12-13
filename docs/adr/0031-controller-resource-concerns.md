# ADR 0031 利用者側は ApplicationController を直接継承し、親リソースの取得に Concern を使う

- Status: Accepted
- Date: 2026-12-14
- Linear: [LET-70](https://linear.app/lettuce222/issue/LET-70)
- Supersedes: [ADR 0022](0022-use-one-controller-base-per-namespace.md)

## 背景

名前空間ごとに基底クラスを設けると、コントローラの配置を変えるたびに継承先が変わる。注文のキャンセルや評価投稿を読むときに、どの注文をいつ取得するかを継承先までたどる必要もあった。ルートに合わせたディレクトリ構成を維持しながら、各コントローラが必要とする処理を宣言できるようにする。

## 決定

利用者向けのコントローラは名前空間の深さにかかわらず `ApplicationController` を直接継承する。親リソースが必要な場合は、対象のコントローラで次の Concern を読み込む。

| 操作 | コントローラ | 取得方法 |
|---|---|---|
| キャンセル・評価投稿 | `Orders::CancellationController`、`Orders::ReviewsController` | `OrderScoped` が `order_id` を使って本人の注文から取得する |
| 新規注文 | `DailyMenus::OrdersController` | `DailyMenuScoped` が `daily_menu_id` で献立を取得する。販売状態と受付期間は注文確定時に検証する |
| 既存注文の表示・編集・更新 | `OrdersController` | `id` を使って本人の注文から取得する |

各 Concern は `included` で親リソース取得用のコールバックを登録する。今回の3コントローラでは `no_store` と `require_user` の後に Concern を読み込む。認証とキャッシュ制御の共通化は別途検討する。

取得するモデルが呼び出し元から分かるように、メソッド名や変数名にモデル名を使うときは省略しない。たとえば、日別献立には `set_daily_menu` と `@daily_menu`、配達エリアの一覧には `set_delivery_areas` と `@delivery_areas` を使う。ビューやスペックでも同じ名前を使う。

管理画面は管理者認証を一律に適用するため、名前空間の深さにかかわらず `Admin::BaseController` を直接継承する。この基底クラスは `ApplicationController` を継承する。Devise のセッションと Rails のヘルスチェックには引き続きフレームワークの親クラスを使う。

## 影響と検証

基底クラスで一括登録する場合と比べて、Concern は読み込みの漏れや順序に注意が必要になる。リクエストスペックで未ログイン時の転送、本人以外の注文の拒否、フォームのキャッシュ制御を確認する。`Hirudoki/ControllerBase` で継承先を確認し、Concern に移した取得処理にも `Hirudoki/ControllerSetters` と `Hirudoki/StrongParametersMethod` を適用する。

`Hirudoki/ControllerSetters` は `set_*` を、`Hirudoki/ModelVariableName` はインスタンス変数、ローカル変数、メソッドとブロックの引数、RSpec の `let` や名前付き `subject` を確認する。ビュー内の Ruby も確認するため、lint 用の依存関係に `rubocop-erb` を加えた。

両方のルールで [ModelNames](../../lib/rubocop/cop/hirudoki/model_names.rb) の対応表を使う。日別献立、配達エリア、定期注文設定、定期注文生成、登録招待が対象となる。識別子を単語単位で照合するため、`other_menu` は `other_daily_menu` に、`@areas` は `@delivery_areas` に直すよう指摘する。代入する値の型は推論しないため、同じ単語を別の意味で使った場合も指摘する。
