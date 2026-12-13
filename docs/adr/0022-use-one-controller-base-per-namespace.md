# ADR 0022: コントローラの継承をディレクトリ構成に揃える

- Status: Accepted
- Date: 2026-11-24
- Linear: LET-30

## 決定

直下のコントローラはRails標準の `ApplicationController` を継承する。名前空間に共通の基底クラスを置く場合は `BaseController` とする。たとえば `Admin::BentosController` の直接の親は `Admin::BaseController`、その親は `ApplicationController` になる。将来 `Admin::Reports::BaseController` を置く場合、その親は `Admin::BaseController` になる。

管理者認証とキャッシュ制御に加え、管理画面で標準とする保存・削除後の応答を `Admin::BaseController` に置く。弁当・日別献立・配達エリアは基底クラスのprivateメソッドを呼び出し、保存成功時の一覧への遷移、入力エラー時のフォーム再表示、削除結果の通知を共有する。

## 注文配下の操作（2026-12-13、[LET-70](https://linear.app/lettuce222/issue/LET-70)）

注文キャンセルと評価投稿は、ルートの階層に合わせて `Orders::CancellationController` と `Orders::ReviewsController` に置く。`Orders::BaseController` でキャッシュ制御とログイン確認を行い、`set_order` で `order_id` に対応する注文を本人の注文から取得する。ルートは `scope module: :orders` で既存のURLとヘルパー名を維持する。

## 検証

RuboCopの `Hirudoki/ControllerBase` は、配置ディレクトリに応じた直接の親を検査する。RailsのヘルスチェックとDeviseのセッションはフレームワークの実装を利用するため、該当ファイルと親クラスの組み合わせを指定する。
