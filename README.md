# ひるどき

日替わり弁当宅配サイト「ひるどき」のRailsアプリケーションです。

## Requirements

- [Mise](https://mise.jdx.dev/installing-mise.html)
- Ruby 4.0.10（`.ruby-version`）
- PostgreSQL 18
- Bundler 4.1.0（`Gemfile.lock`）
- libvips（画像処理用）

バージョン判断は [ADR 0008](docs/adr/0008-pin-runtime-and-dependency-versions.md)、テスト方針は [ADR 0009](docs/adr/0009-use-rspec-capybara-and-red-green-refactor.md) を参照してください。

## Setup

macOS で Homebrew を使う場合は、Mise と PostgreSQL、libvips をインストールして PostgreSQL を起動します。

```sh
brew install mise postgresql@18 vips
brew services start postgresql@18
```

リポジトリのルートで、Mise が `.ruby-version` を読み込む設定を有効にしてセットアップします。

```sh
mise trust
mise install
mise exec -- ruby -v
mise exec -- bundle install
mise exec -- bin/rails db:prepare
```

シェルで Mise を有効にすると、以降は `bin/dev` や `bundle exec rspec` を直接実行できます。fish の場合は `mise activate fish | source` を実行します。ほかのシェルの設定は [Mise のシェル設定](https://mise.jdx.dev/cli/activate.html) を参照してください。

## Development

RailsとTailwind CSSを起動し、ブラウザで http://localhost:3000/ を開きます。

```sh
bin/dev
```

## Test and quality checks

まとめて確認するには `bin/ci` を実行します。個別に実行する場合は、使うツールのグループを `BUNDLE_WITH` で有効にします。

```sh
bundle exec rspec
BUNDLE_WITH=lint bundle install
BUNDLE_WITH=lint bin/rubocop --no-parallel --cache false
BUNDLE_WITH=security bundle install
BUNDLE_WITH=security bin/brakeman --no-pager
BUNDLE_WITH=security bin/bundler-audit
```

system specを含む実行前に `RAILS_ENV=test bin/rails db:prepare` と `bin/rails tailwindcss:build` を実行します。初回はSelenium ManagerによるChrome・driverの取得にネットワークが必要です。詳しいTDD手順は [テスト運用](docs/testing/tdd.md) を参照してください。

## Architecture decisions

重要な意思決定と代替案は [設計判断の一覧](docs/adr/) に記録しています。

- 注文確定・個数変更は、利用者と献立を同じ順序でロックします。残数は、キャンセル済みを除いた注文から算出します。[注文の競合制御と定期生成](docs/adr/0024-serialize-order-writes-and-key-recurring-generation.md)
- 朝10時の締切は日本時間で判定します。注文の単価と割引単価を保存し、月別請求は提供月のキャンセルされていない注文の保存済み合計を足します。[締切の設計判断](docs/adr/0023-order-cutoff-in-japan.md)
- 利用者と管理者は認証と管理画面への権限を分けています。[管理者認証の設計判断](docs/adr/0020-separate-administrator-access.md)

## Requirement traceability

PDFの要件・受入確認方法・Linearチケットの対応は [要件対応表](docs/requirements/traceability.md) を参照してください。実装後のテスト・本番確認の証跡も同表の要件IDと関連付けます。

## Deployment

RenderのBlueprintで `render.yaml` を読み込みます。buildは `bin/render-build.sh`、pre-deployは `bin/render-pre-deploy.sh`、起動はPumaです。`/up` はDB接続を含むヘルスチェックです。DB接続情報とSECRET_KEY_BASEはRenderが生成・注入します。

Blueprintの新規作成時に、登録メール用の `MAIL_FROM`（確認済みの送信元）、`SMTP_USERNAME`（SMTPログイン）、`SMTP_PASSWORD`（SMTPキー）を入力します。[Renderの仕様](https://render.com/docs/blueprint-spec#prompting-for-secret-values)では、既存環境の同期時に `sync: false` の項目を無視します。同期後にEnvironmentで3項目が揃っていることを確認し、不足分だけを手動で追加してください。

Blueprintから削除した環境変数も既存のサービスには残ります。移行時は同期後にEnvironmentで `RAILS_LOG_TO_STDOUT` の明示設定だけを削除します。[Renderのデフォルト値](https://render.com/docs/environment-variables)はそのままにします。デプロイ後にトップページを開き、RenderのLogsにリクエストが記録されることと、`/up` が200を返すことを確認してください。

本番URL: https://hirudoki.onrender.com/ 。検証記録は [Walking Skeleton](docs/testing/walking-skeleton.md) を参照してください。

認証された本番シェルから `bin/rails runner script/storage-smoke.rb` を実行すると、同じblobを再利用して保存済み画像を検証し、表示用pathとチェックサムを出力します。

## 確認用データとテストアカウント

開発環境のセットアップ後に、次のコマンドで確認用データを投入します。

```sh
bin/rails runner db/seeds/demo.rb
```

| 役割 | ログイン画面 | 開発環境のメールアドレス | 開発環境のパスワード |
|---|---|---|---|
| 利用者 | `/users/sign_in` | `demo-user@example.test` | `hirudoki-local-user` |
| 管理者 | `/admin/sign_in` | `demo-admin@example.test` | `hirudoki-local-admin` |

和食・洋食・中華・ヘルシーの日替わり弁当と配達エリアを登録します。実行日の日本時間を基準に、当日から14日先まで各日4タイプの献立を用意します。利用者には月曜から金曜までの定期注文設定を登録します。

- 利用者でログインすると献立一覧が開きます。提供日で絞り込み、受付中の献立から注文できます。
- 管理者の「定期注文生成」では、受付期間内の平日を指定して注文を生成できます。同じ日を再度指定すると、生成済みの設定がスキップされたことを確認できます。

本番ではRenderのシェルで、提出用として用意した管理者・利用者のメールアドレスとパスワードをそれぞれ `SEED_ADMIN_EMAIL`、`SEED_ADMIN_PASSWORD`、`SEED_USER_EMAIL`、`SEED_USER_PASSWORD` に設定し、`RAILS_ENV=production bin/rails runner db/seeds/demo.rb` を実行します。本番のログイン情報は提出時に別途共有します。本番の入口は[利用者ログイン](https://hirudoki.onrender.com/users/sign_in)と[管理者ログイン](https://hirudoki.onrender.com/admin/sign_in)です。

### 本番の確認手順

1. 利用者でログインし、明日以降の提供日を選びます。献立の「注文手続き」から個数と配達先を指定し、マイページで注文を開きます。
2. 管理者でログインし、「製造・配達リスト」で同じ提供日を選びます。「利用者一覧」から確認用利用者を開くと、提供月の請求額を確認できます。
3. 定期注文を試すには、管理画面の「定期注文生成」で、手動注文とは別の受付期間内の平日を選びます。同じ日をもう一度指定すると、生成済みの設定のスキップ理由が表示されます。

シードは画像が未登録の確認用弁当に写真を追加します。焼き鮭のり弁当にはトップと同じ写真を使います。ほかの確認用弁当には、献立に合わせて生成したイメージ画像を使います。

動作確認期間が変わったら、このコマンドを再実行して新しい提供日を補います。作成済みのアカウントのパスワード・既存の定期設定・登録済みの同日同タイプの献立はそのまま使います。既存献立の弁当が非販売のときは、実行結果に対象の日付とタイプを表示します。

## 指定以外のテーブル

- `registration_invitations` はメール確認前の招待と送信日時を保持するために追加しています。登録が済んだ招待を利用者に紐づけ、リンクの再利用を防ぎます。
- `active_storage_blobs`、`active_storage_attachments`、`active_storage_variant_records` は、弁当画像のメタデータ、弁当との関連、変換済み画像をRails標準のActive Storageで管理するために追加しています。

## 利用者登録とメール

利用者はメールのリンクを開いてから氏名・電話番号・パスワードを登録します。メール確認が済むまでは registration_invitations に招待を記録します。リンクには発行時の sent_at を含め、招待の最終送信日時と照合します。再送時は同じ招待の行をロックし、送信に成功すると新しいリンクだけが使えるようになります。登録と同じトランザクションで招待に利用者を紐づけ、その後はリンクを使えなくします。招待の created_at と sent_at に初回発行と最終送信の日時が残り、利用者の created_at から登録日時を確認できます。リンクは30分有効、同一アドレスへの再送は1分後からです。登録用パスワードは半角英数字・記号で6〜72文字とし、空白は使えません。

送信元の MAIL_FROM はアプリの起動時に読み込むため、変更後は再起動してください。未設定時の送信元は`ひるどき <registration@example.test>`です。開発時のメールは `tmp/mails` に保存します。本番のメール設定は[デプロイ手順](#deployment)を参照してください。初期設定は smtp-relay.brevo.com の587番ポートでSTARTTLSを使います。別の配信先を使う場合は SMTP_ADDRESS と SMTP_PORT で指定できます。メール内のURLは Render の RENDER_EXTERNAL_HOSTNAME を使います。

トップの弁当写真は[毒島みるく撮影の鮭のり弁当（CC0）](https://commons.wikimedia.org/wiki/File:Nori_bento_with_grilled_salmon_lunch_box_of_Lawson.jpg)です。

## 管理者ログイン

管理用URLは `/admin` です。管理者を作成するには、対象環境で `SEED_ADMIN_EMAIL` と `SEED_ADMIN_PASSWORD` を設定して `bin/rails db:seed` を実行します。管理者の氏名は `SEED_ADMIN_NAME` で指定でき、省略時は「管理者」です。シードは同じメールアドレスの管理者がいれば既存の認証情報を保ちます。初期化後はシード用のパスワードを環境から外せます。
