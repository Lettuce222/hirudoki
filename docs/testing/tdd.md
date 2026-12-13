# TDDと確認の運用

## LET-12: テスト構成のTODO

- [x] 実ブラウザのsystem specを追加し実行失敗を確認（matcher誤用とBrave/driver不一致を検出。業務実装のRedとは別の基盤診断）
- [x] Capybaraとheadless Chromeを設定してPC・モバイルを実行（Green）
- [x] setupを整理し、全3specがGreenのまま（Refactor）
- [x] 同じsystem specをGitHub Actions上で実行（[CI 43836448516](https://github.com/Lettuce222/hirudoki/actions/runs/43836448516)、コミットdc81bb5、全4ジョブ成功）

確認日: 2026-11-16。Ruby 3.4.12 / PostgreSQL 18 / headless Chromeでローカル3 examples, 0 failures。CIでもtest・lint・scan_ruby・scan_jsが成功。Braveのdriver不一致はChromeへ統一して解消した。

## 仕様ごとの進め方

1. 対応表の要件IDと対象チケットを確認し、正常系・異常系・境界値のTODOリストをチケットへ書く。
2. 最小の振る舞いを示すテストを1件書いて実行する。意図した理由の失敗を確認してから実装する。依存不足などの失敗は業務テストのRedと区別する。
3. そのテストを通す最小の実装をする。必要に応じて仮実装・三角測量を使い、未検証の一般化を避ける。
4. Greenを保ちながら重複・責務・名前を整理する。Redの途中で別機能を広げない。
5. TODOを一つずつ繰り返す。model specで制約と複数モデルの業務、request specでHTTP/認可、system specで画面操作を検証する。
6. 各スライスで入力エラー・認可・必要な競合条件・PC/モバイルを揃え、開発確認→本番反映→本番スモーク確認まで終えてDoneにする。

PDFで指定されたmodel specとsystem specは実業務の実装とともに書く。requestだけで置き換えない。中身のないモデルをテスト種別を満たす目的で作らない。

## スペックの設計とレビュー

[ADR 0027](../adr/0027-organize-specs-by-behavior.md) に沿い、業務ルールはmodel、認可とHTTP応答はrequest、実際の画面操作と連携はsystemで確認する。

1. `bundle exec rspec spec/system --dry-run --format documentation` で、例の名前から条件、操作、期待結果が分かるか読む。これは動作確認にはならない。
2. 途中の操作を分けると見逃す不具合を考える。設定から生成した注文が本人の注文履歴に載ることは一緒に通す。設定の無効化は保存済みの設定から始める。
3. 遷移できなければその時点で止める。到達した画面で独立に確認できる期待値は次のようにまとめる。

```ruby
expect(page).to have_current_path(profile_path)
within("li", text: "2028-02-29 提供") do
  aggregate_failures "確定した注文" do
    expect(page).to have_text("2個")
    expect(page).to have_text("1,404円")
    expect(page).to have_text("駅前一丁目3番地")
  end
end
```

分割・移動したときは、元の例が保証していた画面やエラーの確認がどこに残ったかを照合する。ブラウザ操作が増える場合は変更前後で同じ条件の `bundle exec rspec spec/system --profile 10` を比較し、全RSpecとCIの結果も確認する。

## テストデータ・時刻・ブラウザ

- FactoryBotの明示的なfactoryを用意する。通常は必要な関連だけ作成し、本番seedには依存しない。
- transactional fixturesを使う。競合テストは別接続と明示的な後始末を設計する。
- Railsのtime helpersで固定時刻を使い、実時間待ちやsleepに依存しない。
- system specは常にSeleniumのheadless Chrome。Turbo/Stimulusを含む実際のJavaScriptを動かす。
- CI・ローカルともChromeを使う。Selenium Managerが対応するブラウザとドライバーを解決する。既存Braveはバージョン判定とdriverに不一致が出たため標準にはしない。
- PC 1280×900、モバイル390×844を基準にし、追加の崩れ確認も各スライスで行う。初回Chrome/driver取得はネットワークが必要。
- ローカルとCIで `RAILS_ENV=test bin/rails db:prepare`、`bin/rails tailwindcss:build`、`bundle exec rspec` を共通実行する。

## アクセシビリティ検査

`bundle exec rspec spec/system/home_spec.rb` で、PCとモバイルのホーム画面をaxeで検査できる。
新しい主要画面やフォームのエラー状態では、対象画面が表示されたことを確認した後、system specに次の期待値を追加する。

```ruby
expect(page).to be_axe_clean.according_to(:wcag2a, :wcag2aa, :wcag21a, :wcag21aa, :wcag22aa)
```

違反時はRSpecの出力にルールIDと要素のセレクターが出る。GitHub Actionsの失敗時はスクリーンショットを `system-spec-failures` アーティファクトで参照できる。
