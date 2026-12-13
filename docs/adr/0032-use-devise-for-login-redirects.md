# ADR 0032 利用者と管理者の認証とログイン後の転送に Devise を使う

- Status: Accepted
- Date: 2026-12-14
- Linear: [LET-62](https://linear.app/lettuce222/issue/LET-62)

## 背景

利用者側では各コントローラで `require_user` を呼び、未ログインならトップページに戻していた。管理者側では `Admin::BaseController` が Devise を使って管理者ログイン画面に案内していた。どちらもログイン後の遷移先を固定していたため、開こうとした画面をもう一度探す必要があった。

## 決定

[ADR 0031](0031-controller-resource-concerns.md) の継承関係を維持し、利用者の認証を `ApplicationController` の `before_action :authenticate_user!` に集約する。トップページ、登録案内、利用者登録ではこの処理を除外する。`Admin::BaseController` でも利用者認証を除外し、引き続き `authenticate_administrator!` を使う。Devise 自身がセッション用コントローラを認証対象から外す。

未ログインで認証が必要な画面を開いた場合は、利用者と管理者それぞれのログイン画面でログインを促す。ログイン後は Devise 標準の `after_sign_in_path_for` に従い、スコープごとに保存された元のページへ戻る。戻り先がない場合の遷移先だけを、次の各クラスで `signed_in_root_path` を上書きして指定する。

| コントローラ | 戻り先がない場合 |
|---|---|
| `UserSessionsController` | 献立一覧（`daily_menus_path`） |
| `Admin::SessionsController` | 管理画面トップ（`admin_root_path`） |

既存のルート名と URL、利用者登録直後とログアウト後の遷移は維持する。

## 選択肢と影響

各画面で認証を指定すると、新しい画面で指定を忘れるおそれがある。基底クラスに集約するため、公開画面を追加するときは明示的に認証を除外する。

Devise が探す `user_root_path` と `administrator_root_path` をルーティングに追加する案も検討した。既存の画面に別名を加えず、注文のルートや献立一覧へのリンクも維持できるため、各セッション用コントローラで既定の遷移先を指定する。

## 検証方針

両方のスコープで、未ログイン時の通知、クエリを含む元のページへの復帰、戻り先がない場合の遷移を確認する。公開画面を開けること、利用者と管理者のログイン状態と戻り先が独立していることも確認する。Devise が復帰用に保存するのは通常の GET リクエストであり、注文の送信などは再実行しない。
