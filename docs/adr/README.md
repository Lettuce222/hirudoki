# Architecture Decision Records

このディレクトリには、「ひるどき」の設計・技術・運用に関する重要な意思決定を記録する。

## 運用ルール

- ファイル名は `NNNN-kebab-case-title.md` とする。
- 番号は連番とし、一度割り当てた番号を再利用しない。
- 検討中は `Proposed`、合意後は `Accepted` とする。
- 決定を変更するときは過去のADRを書き換えず、新しいADRから `Superseded` にする。
- 採用案だけでなく、判断基準、比較した選択肢、トレードオフを残す。
- 外部サービスの料金や仕様など変化し得る情報には確認日と一次情報へのリンクを付ける。
- 実装とADRが食い違った場合は、同じ変更内でADRも更新する。

## Status

- `Proposed`: 検討中
- `Accepted`: 合意済み
- `Rejected`: 検討したが不採用
- `Superseded`: 後続ADRにより置き換え済み

## Index

| ADR | Status | Decision |
|---|---|---|
| [0000](0000-use-architecture-decision-records.md) | Accepted | 重要な意思決定をADRで記録する |
| [0001](0001-deliver-production-ready-vertical-slices.md) | Accepted | 本番稼働可能な縦方向のスライスで開発する |
| [0002](0002-use-rails-full-stack.md) | Accepted | Railsフルスタックを採用する |
| [0003](0003-select-hosting-platform.md) | Accepted | ホスティング基盤としてRenderを採用する |
| [0004](0004-use-hotwire-and-tailwind.md) | Accepted | ERB、Hotwire、Tailwind CSSを採用する |
| [0005](0005-use-devise-for-authentication.md) | Accepted | 利用者と管理者の認証にDeviseを採用する |
| [0006](0006-track-decisions-and-delivery-in-linear.md) | Accepted | 意思決定待ちと実装進捗をLinearで管理する |
| [0008](0008-pin-runtime-and-dependency-versions.md) | Accepted | Ruby 3.4.12・Rails 8.1.4.1・PostgreSQL 18を固定する |
| [0009](0009-use-rspec-capybara-and-red-green-refactor.md) | Accepted | RSpec・Capybara・SeleniumでTDDを行う |
| [0010](0010-use-a-private-submission-repository.md) | Accepted | 個人の非公開リポジトリで準備し提出時に採点者へ共有する |
| [0011](0011-retain-vips-after-image-processing-upgrade.md) | Accepted | image_processing 2系への更新でVipsの直接依存を維持する |
| [0012](0012-deploy-with-blueprint-ci-gate-and-persistent-disk.md) | Accepted | BlueprintとDB/画像Diskの分離で本番を構築する |
| [0013](0013-gate-deploys-on-tested-ci-checks.md) | Accepted | CI成功を本番反映の条件とする |
| [0014](0014-enforce-design-rules-with-static-checks.md) | Accepted | 機械判定できる設計ルールをRuboCopと構造specへ移す |
| [0015](0015-enforce-restful-controller-actions-with-a-local-cop.md) | Accepted | controllerのpublicメソッドをローカルcopで標準7アクションに限定する |
| [0016](0016-require-approved-screen-flows-before-ux-changes.md) | Accepted | UX変更は画面遷移の本人承認後に実装する |
| [0017](0017-check-accessibility-with-axe-in-system-specs.md) | Accepted | system specでaxeのアクセシビリティ検査を行う |
| [0018](0018-use-smtp-for-registration-mail.md) | Accepted | 登録確認メールの配送にBrevoのSMTPを使う |
| [0019](0019-enforce-catalog-constraints.md) | Accepted | 弁当タイプを弁当に持たせ、提供日ごとの重複をRailsで防ぐ |
| [0020](0020-separate-administrator-access.md) | Accepted | 管理者の認証と画面を利用者から分ける |
| [0021](0021-use-deterministic-dates-in-specs.md) | Accepted | specの入力日は固定し、現在に依存する仕様は基準日時を明示する |
| [0022](0022-use-one-controller-base-per-namespace.md) | Superseded | コントローラの継承をディレクトリ構成に揃える |
| [0023](0023-order-cutoff-in-japan.md) | Accepted | 日本時間10:00から当日分を締め切る |
| [0024](0024-serialize-order-writes-and-key-recurring-generation.md) | Accepted | DB制約・条件付き更新・固定順の行ロックで競合を扱う |
| [0025](0025-share-customer-ui-with-rails-ui.md) | Accepted | Rails UIで利用者・管理者画面のフォームと外観を揃える |
| [0026](0026-stack-form-fields.md) | Accepted | 登録・編集フォームの入力項目を縦一列にする |
| [0027](0027-store-order-status-keys.md) | Accepted | 注文状態は enum のキーを保存し、表示名は I18n で管理する |
| [0028](0028-daily-menu-sales-and-order-validation.md) | Accepted | 献立の一覧掲載条件と注文確定時の検証を分ける |
| [0029](0029-organize-specs-by-behavior.md) | Accepted | 一つの振る舞いをどの層で検証するか決める |
| [0030](0030-bento-details-and-reviews.md) | Accepted | 弁当ごとに詳細と評価を表示し、注文ごとに評価を受け付ける |
| [0031](0031-controller-resource-concerns.md) | Accepted | 利用者側は ApplicationController を直接継承し、親リソースの取得に Concern を使う |
| [0032](0032-use-devise-for-login-redirects.md) | Accepted | 利用者と管理者の認証とログイン後の転送に Devise を使う |
