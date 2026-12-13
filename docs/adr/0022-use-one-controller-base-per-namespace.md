# ADR 0022: コントローラの継承をディレクトリ構成に揃える

- Status: Accepted
- Date: 2026-11-24
- Linear: LET-30

## 決定

直下のコントローラはRails標準の `ApplicationController` を継承する。名前空間に共通の基底クラスを置く場合は `BaseController` とする。たとえば `Admin::BentosController` の直接の親は `Admin::BaseController`、その親は `ApplicationController` になる。将来 `Admin::Reports::BaseController` を置く場合、その親は `Admin::BaseController` になる。

管理者認証とキャッシュ制御に加え、管理画面で標準とする保存・削除後の応答を `Admin::BaseController` に置く。弁当・日別献立・配達エリアは基底クラスのprivateメソッドを呼び出し、保存成功時の一覧への遷移、入力エラー時のフォーム再表示、削除結果の通知を共有する。

## 注文配下の操作（2026-12-13、[LET-70](https://linear.app/lettuce222/issue/LET-70)）

注文キャンセルと評価投稿は、ルートの階層に合わせて `Orders::CancellationController` と `Orders::ReviewsController` に置く。`Orders::BaseController` でキャッシュ制御とログイン確認を行い、`set_order` で `order_id` に対応する注文を本人の注文から取得する。ルートは `scope module: :orders` で既存のURLとヘルパー名を維持する。

## 日別献立からの注文（2026-12-13、[LET-70](https://linear.app/lettuce222/issue/LET-70)）

新規注文では `daily_menu_id` から提供日の献立を取得する。`module: :daily_menus` で `new` と `create` を `DailyMenus::OrdersController` に割り当てる。`DailyMenus::BaseController` はキャッシュ制御、ログイン確認と献立の取得を担当する。注文手続きに必要な配達エリアは子コントローラで取得する。

既存注文の `show`、`edit`、`update` は `OrdersController` に残す。これらの操作では `id` を使い、ログイン中の利用者の注文から対象を取得する。

## 検証

RuboCopの `Hirudoki/ControllerBase` は、配置ディレクトリに応じた直接の親を検査する。RailsのヘルスチェックとDeviseのセッションはフレームワークの実装を利用するため、該当ファイルと親クラスの組み合わせを指定する。
