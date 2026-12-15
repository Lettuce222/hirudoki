# PDF要件とLinearチケットの対応表

基準日は2026年11月16日です。

原典は配布PDF『技術試験「ひるどき」課題とレギュレーション』（全11ページ）です。

進捗の正本: [Linear「ひるどき 技術試験」](https://linear.app/lettuce222/project/ひるどき-技術試験-e8f010c8e2bd)

## この表の使い方

PDFの仕様から実装担当チケットを探し、期待する振る舞いを確認するための表。要件欄は原典の要約、確認方法欄はこのプロジェクトで補った受入シナリオであり、PDFへの追加要件ではない。ページ番号はPDFの1始まりのページ番号。

**チケットがあることは実装済みを意味しない。初版では全要件が未確認であり、その後確認した範囲だけを末尾の証跡表へ追記する。** 作業状態はLinearで管理する。受入確認は開発環境、次いで本番環境で行う。各スライスの完了時点でテスト・入力堅牢性・PC/モバイル対応を揃える。

- `F-xxx`: 利用者・管理者の機能要件。
- `B-xxx`: 業務ルール。関連機能と組み合わせて確認する。
- `D-xxx`: DB設計。画面だけでは証明できない項目はschema・model specも確認する。
- `Q-xxx`: 品質・提出・運用条件。
- `X-xxx`: 対象外・任意。未実装でも要件漏れにしない。

## 利用者向け機能

| 要件ID | PDF出典 | 要件 | 操作・期待結果 | 対応チケット |
|---|---|---|---|---|
| F-001 | p.3 / 1-0 | 氏名・メール・パスワード・電話番号で利用者登録 | 4項目を入力して登録できる。必須項目不足は保存されず修正できる | [LET-26]・[LET-57]・[LET-58]・[LET-67] |
| F-002 | p.3 / 1-0 | メール・パスワードでログイン、メールは一意 | 登録情報でログインでき、誤パスワードと重複メール登録は拒否される | [LET-26]・[LET-57]・[LET-61]・[LET-62]・[LET-67] |
| F-003 | p.3 / 1-0 | 管理者はシードで用意し、画面から作成しない | シード管理者でログインでき、管理者登録画面がない | [LET-28]・[LET-44]・[LET-62] |
| F-004 | p.3 / 1-1 | 献立を提供日・弁当タイプで絞り込み | 各条件・組み合わせを指定し、条件に一致する献立だけ表示される | [LET-31]・[LET-60] |
| F-005 | p.3 / 1-1 | 一覧に弁当名・タイプ・価格・画像・残数 | 献立一覧で5項目を確認でき、注文後の残数も整合する | [LET-31]・[LET-34]・[LET-60] |
| F-006 | p.3 / 1-1 | 詳細に弁当名・説明・タイプ・税抜価格・画像1枚・平均評価・評価一覧 | 弁当詳細の全項目を確認し、同じ弁当の評価と平均値が提供日をまたいで反映される | [LET-31]・[LET-37]・[LET-70] |
| F-007 | p.3 / 1-2 | 提供日・弁当・1〜3個・エリア・住所で注文 | 有効な入力で注文し、指定した内容が注文詳細に表示される | [LET-33]・[LET-34]・[LET-60] |
| F-008 | p.3 / 1-2 | 有効な配達エリアだけ選択可能 | 無効エリアは選択肢に出ず、不正な値の送信も拒否される | [LET-33]・[LET-34] |
| F-009 | p.3 / 1-2 | 住所とエリアは作成日時が最新の注文から初期表示、状態不問。履歴なしは空欄 | 初回は両方空欄。キャンセル済みを含む最新注文のエリア・住所が次回フォームに入る | [LET-33] |
| F-010 | p.4 / 1-2 | 残数がある場合のみ注文 | 残数以上の個数を指定すると保存されない（詳細はB-004〜006） | [LET-34] |
| F-011 | p.4 / 1-2 | 月末締め請求書払いのみ、注文時決済なし | 決済情報なしで注文でき、オンライン決済処理を要求されない | [LET-33]・[LET-43] |
| F-012 | p.4 / 1-2 | 注文完了後にマイページへ表示 | 注文成功後にマイページで同じ注文を確認できる | [LET-33]・[LET-35] |
| F-013 | p.4 / 1-3 | 曜日ごとに個別弁当ではなく4タイプから1つ選ぶ | 和食・洋食・中華・ヘルシーのいずれか、個数・エリア・住所・有効状態を設定できる | [LET-38] |
| F-014 | p.4 / 1-3 | 1利用者1曜日1件、月〜金のみ | 同一曜日の重複登録は拒否。土日は選択肢に出ず、不正送信も拒否される | [LET-38] |
| F-015 | p.4 / 1-3 | 定期設定の一覧・登録・編集、削除せず無効化 | 作成・編集・無効化を確認し、削除操作が提供されていない | [LET-38] |
| F-016 | p.4 / 1-3 | 生成注文も通常注文同様にマイページ表示、個数変更・キャンセル可能 | 定期生成後に同じ一覧・詳細から締切前の変更とキャンセルができる | [LET-35]・[LET-36]・[LET-39] |
| F-017 | p.4 / 1-4 | 自分の注文履歴を一覧・詳細で参照 | 自分の注文が表示され、別利用者の注文URLは参照できない | [LET-35]・[LET-28]・[LET-69] |
| F-018 | p.4 / 1-4 | 締切前の個数変更・キャンセル | 締切前は成功し、締切後は拒否（境界時刻はB-001参照） | [LET-36] |
| F-019 | p.4 / 1-4 | 変更前個数を戻して残数を判定し、同日上限も守る | 残数0でも現在の注文枠を使った変更を正しく判定。変更後の残数・同日合計を確認 | [LET-36] |
| F-020 | p.4 / 1-4 | 変更時は注文時単価・割引単価で合計を再計算 | 注文後に価格を変えてから数量変更しても、注文時単価・割引が使われる | [LET-32]・[LET-36] |
| F-021 | p.4 / 1-4 | 受取済み注文に5段階評価＋コメントを1回だけ投稿 | 受取済みで投稿成功。未受取・キャンセル済みと二度目の投稿は拒否 | [LET-37]・[LET-41]・[LET-70] |

## 管理者向け機能

| 要件ID | PDF出典 | 要件 | 操作・期待結果 | 対応チケット |
|---|---|---|---|---|
| F-022 | p.4 / 2-1 | 弁当の登録・編集・削除 | 名称・説明・タイプ・税抜価格・表示順を登録・編集し、削除条件はB-031で確認 | [LET-29]・[LET-30] |
| F-023 | p.4 / 2-1、p.8 | 販売・非販売の切替、非販売は利用者側非表示 | 非販売へ変更し利用者の献立一覧に表示されず、注文も拒否される | [LET-30]・[LET-31]・[LET-34]・[LET-60] |
| F-024 | p.4 / 2-1 | 弁当画像を1枚登録 | 管理画面から登録し、利用者一覧・詳細で表示を確認 | [LET-30]・[LET-27] |
| F-025 | p.4 / 2-2 | 配達エリアの登録・編集・有効切替・条件付き削除 | エリア名・郵便番号・有効状態を変更し、無効化と削除条件B-033を確認 | [LET-29]・[LET-30] |
| F-026 | p.5 / 2-3 | 提供日×弁当の献立を登録・編集・削除・一覧、提供数上限設定 | 献立を作成・変更して一覧へ反映。0以上の上限を設定。削除条件B-032を確認 | [LET-29]・[LET-30] |
| F-027 | p.5 / 2-3 | 同じ提供日に同タイプの献立は1件のみ | 同日・同タイプの別弁当、同日・同弁当の重複登録が拒否される | [LET-29]・[LET-30] |
| F-028 | p.5 / 2-4 | 管理画面から対象日を指定して定期注文を手動生成 | 対象日を指定して実行し、対象設定に対応する注文が作成される | [LET-39] |
| F-029 | p.5 / 2-4 | 生成件数とスキップ設定の利用者名・理由を表示 | 成功・スキップが混在するデータで、件数と対象者・理由を確認 | [LET-40] |
| F-030 | p.5 / 2-5 | 全注文の一覧・詳細・状態変更 | 管理者が注文済・受取済・キャンセル済へ変更し、再表示でも保持される | [LET-41]・[LET-69] |
| F-031 | p.5 / 2-6 | 指定日の弁当ごとの合計個数を製造用に表示 | 複数注文を用意して日付を指定し、弁当別合計を照合 | [LET-42] |
| F-032 | p.5 / 2-6 | 注文別エリア・住所・電話番号・弁当名・個数を配達用に表示 | 指定日の各注文と5項目を照合 | [LET-42] |
| F-033 | p.5 / 2-6 | 製造・配達リストからキャンセル注文を除外 | 注文をキャンセルすると両リストから対象個数・行が除外される | [LET-42]・[LET-41] |
| F-034 | p.5 / 2-7 | 登録利用者の一覧・参照 | 管理者が利用者一覧と詳細を表示できる | [LET-43] |
| F-035 | p.5 / 2-7 | 利用者ごとに指定月の請求金額を表示 | 利用者と月を変えて請求額を確認。算定はB-029〜030で照合 | [LET-43] |

## 業務ルール

| 要件ID | PDF出典 | 要件 | 操作・期待結果 | 対応チケット |
|---|---|---|---|---|
| B-001 | p.5 / 3-1 | 提供日当日の10:00が注文・数量変更・キャンセルの締切 | 固定時刻で09:59:59・10:00:00・10:00:01を確認。09:59:59は受付、10:00:00以降は締切 | [LET-18]・[LET-34]・[LET-36]・[LET-60] |
| B-002 | p.5 / 3-1 | 締切後の献立には注文できず、利用者は変更・キャンセル不可 | 締切後の当日献立へ直接送信しても注文・変更・キャンセルが拒否される | [LET-34]・[LET-36]・[LET-60] |
| B-003 | p.5 / 3-1 | 締切後の注文は原則請求対象、管理者キャンセルは例外 | 未受取でも請求対象。管理者がキャンセルすると請求から外れる | [LET-41]・[LET-43] |
| B-004 | p.5〜6 / 3-2 | 提供数上限は提供日×弁当の手動注文枠 | 日付・弁当を変え、枠が混ざらないことを確認 | [LET-29]・[LET-34] |
| B-005 | p.6 / 3-2 | 残数=max(0,上限−キャンセル以外の全注文個数) | 手動・定期注文を合算し、上限超過時も画面は0。キャンセルした個数は控除しない | [LET-34]・[LET-39] |
| B-006 | p.6 / 3-2 | 残数が希望個数未満なら手動注文不可 | 残数2に3個は失敗、2個は成功。キャンセル後に枠が戻る | [LET-34]・[LET-36] |
| B-007 | p.6 / 3-3 | 定期生成の対象日は当日〜14日先。過去と締切後の当日は禁止 | 過去・当日・14日先・15日先、当日締切前後を確認 | [LET-18]・[LET-39] |
| B-008 | p.6 / 3-3 | 土日は何も生成しない | 土曜・日曜を指定し0件であることを確認 | [LET-39] |
| B-009 | p.6 / 3-3 | 曜日が一致する有効な設定のみ生成 | 同一利用者を含む曜日違い・無効設定は生成されない | [LET-38]・[LET-39] |
| B-010 | p.6 / 3-3 | 定期生成は残数を見ず上限を超えて生成 | 手動枠が0でも定期注文は作成される。その後の手動注文は残数不足で拒否 | [LET-39]・[LET-34] |
| B-011 | p.6 / 3-3 | 対象日かつ同タイプで販売中の献立を割り当て、生成注文が参照 | 設定のタイプと生成注文の実際の弁当・提供日を照合 | [LET-39]・[LET-32] |
| B-012 | p.6 / 3-3 | 対象タイプの販売中献立なしはスキップ | 未登録と非販売の各ケースで未生成となり、利用者名と理由が出る | [LET-39]・[LET-40] |
| B-013 | p.6 / 3-3 | エリアが無効になった設定はスキップ | 設定後にエリア無効化し、未生成・理由表示を確認 | [LET-39]・[LET-40] |
| B-014 | p.6 / 3-3 | 生成でその利用者の同日合計3個を超える設定はスキップ | 既存注文2個＋設定2個は未生成、既存1個＋設定2個は生成 | [LET-39]・[LET-40] |
| B-015 | p.6 / 3-3 | スキップは設定単位。他曜日の設定へ影響しない | 一曜日で失敗しても別曜日の正常設定が有効なまま生成できる | [LET-39]・[LET-40] |
| B-016 | p.6 / 3-3 | 生成元設定×提供日で二重生成しない | 同日を再実行しても同じ設定からの注文数が増えない | [LET-40] |
| B-017 | p.6 / 3-3 | キャンセル済み生成注文も生成済みとして扱う | 生成→キャンセル→再実行でも注文を作り直さない | [LET-40] |
| B-018 | p.6 / 3-3 | 生成時の単価・割引単価を保存 | 生成後に弁当価格を変えても既存注文の金額が変わらない | [LET-32]・[LET-39] |
| B-019 | p.6 / 3-3 | 設定の変更・無効化は既存生成注文に影響しない | 生成後に設定のタイプ・個数・住所・有効状態を変更しても生成済み注文は保持 | [LET-38]・[LET-39] |
| B-020 | p.6〜7 / 3-4 | 単価は税抜価格、定期は1個50円引き、手動は割引なし | 税抜500円×2個で手動1080円、定期972円を確認 | [LET-32] |
| B-021 | p.7 / 3-4 | 小計=max(0,単価−割引単価)×個数 | 単価30円の定期注文で小計・税・合計が0円となり、負数にならない | [LET-32] |
| B-022 | p.7 / 3-4 | 税率8%、税額の1円未満切り捨て、合計は小計＋税 | 手動税抜101円×1個で税8円・合計109円を照合 | [LET-32] |
| B-023 | p.7 / 3-4 | 税率は一元的に変更可能。税率・弁当価格変更でも既存合計は不変 | specで税率・価格を変更し既存注文合計を確認。コードで税率散在がないか確認 | [LET-16]・[LET-32] |
| B-024 | p.7 / 3-5 | 手動注文の提供日は当日〜14日先 | 過去・15日先を拒否、14日先を受付。当日は締切条件を併用 | [LET-34]・[LET-60] |
| B-025 | p.7 / 3-5 | 1回1〜3個 | 0・4・小数・非数値を拒否、1・3を受付 | [LET-32]・[LET-34] |
| B-026 | p.7 / 3-5 | 1利用者・同一提供日の合計3個まで、キャンセル除外 | 別弁当・手動/定期をまたいで合算し、4個目を拒否。キャンセル後は枠が戻る | [LET-34]・[LET-36]・[LET-39] |
| B-027 | p.7 / 3-5 | 非販売弁当は注文不可 | 非販売化後、既存フォームから送っても拒否 | [LET-30]・[LET-34] |
| B-028 | p.7 / 3-5 | 無効エリアは選択不可 | 無効化後、既存フォームから送っても拒否 | [LET-30]・[LET-34]・[LET-38] |
| B-029 | p.7 / 3-6 | 提供日が指定月に属する非キャンセル注文の保存済み合計を合算 | 注文作成月と提供月をずらし、提供月に計上。月末/翌月初日も照合 | [LET-43] |
| B-030 | p.7 / 3-6 | 受取有無は請求対象に影響せず、管理者キャンセルは除外 | 注文済・受取済は合算し、締切後の管理者キャンセルは除外 | [LET-41]・[LET-43] |
| B-031 | p.7 / 3-7 | 注文（キャンセル含む）または献立が参照する弁当は削除不可 | 注文あり・キャンセル注文のみ・献立のみの各弁当で削除拒否。非販売化は可能 | [LET-29]・[LET-30] |
| B-032 | p.7 / 3-7 | 注文が1件でもある献立は削除不可 | キャンセル注文しかない献立も削除拒否。未参照献立は削除可能 | [LET-29]・[LET-30] |
| B-033 | p.7 / 3-7 | 注文または定期設定が参照するエリアは削除不可 | 各参照パターンで削除拒否。無効化は可能。未参照エリアは削除可能 | [LET-29]・[LET-30]・[LET-38] |
| B-034 | p.5・7 / 2-3・3-8 | 提供日ごと4タイプを登録し、翌月分を前月中に登録する運用 | 管理画面で翌月の献立を登録可能。提出シードの確認期間に4タイプが揃う。登録漏れではB-012のスキップを確認 | [LET-30]・[LET-44]・[LET-45] |

## DB設計（画面確認に加えてschema・model specで照合）

すべての表の項目名は論理名。物理名は自由。型・NULL・一意性・既定値・範囲・参照の役割まで確認する。

| 要件ID | PDF出典 | 指定設計 | 確認方法 | 対応チケット |
|---|---|---|---|---|
| D-001 | p.7〜8 / 4 | 指定8テーブルを削除・役割変更しない。全表に作成/更新日時。追加表は理由をREADMEへ | `db/schema.rb`・`spec/design_rules_spec.rb`で業務8種類と追加したアプリ用テーブルの作成・更新日時を確認。追加テーブルの理由はREADMEに記載 | [LET-16]・[LET-29]・[LET-45]・[LET-46] |
| D-002 | p.8 / 利用者 | 氏名string必須、メールstring必須/一意、ハッシュ化パスワードstring必須、電話string必須 | schema・登録validation・重複拒否・保存値の非平文を確認 | [LET-26] |
| D-003 | p.8 / 管理者 | 氏名string必須、メールstring必須/一意、ハッシュ化パスワードstring必須 | schema・seed・認証specと保存値を確認 | [LET-28] |
| D-004 | p.8 / 弁当 | 弁当名string必須、説明text、タイプstring必須/4種、価格integer必須/0以上、販売boolean必須/既定true、表示順integer必須、画像1枚 | schema・model specで各制約。管理画面で負価格やタイプ不正を拒否 | [LET-29]・[LET-30]・[LET-27] |
| D-005 | p.8 / 配達エリア | エリア名string必須、郵便番号string必須/一意/7桁、有効boolean必須/既定true | schema・model spec、重複/桁数不正を管理画面で拒否 | [LET-29]・[LET-30] |
| D-006 | p.9 / 日別献立 | 提供日date必須、弁当参照必須、上限integer必須/0以上、提供日×弁当一意。同日同タイプも一意。残数カラムなし | schema・model specで制約。残数が注文から算出されることを確認。同タイプ一意はDB/アプリのどちらでも可 | [LET-29]・[LET-30]・[LET-34] |
| D-007 | p.9 / 注文 | 利用者・献立・エリア参照必須、個数integer必須/1〜3、住所string必須、単価/割引単価/税込合計integer必須、状態string必須/既定注文済/3種、生成元設定はNULL可 | 状態は `ordered`（既定）・`received`・`cancelled` を保存。提供日/弁当は献立から辿る。手動の生成元はNULL、定期は設定参照あり | [LET-32]・[LET-39]・[LET-41]・[LET-69] |
| D-008 | p.10 / 定期注文設定 | 利用者参照必須、曜日integer必須/月〜金、タイプstring必須/4種、個数integer必須/1〜3、エリア参照/住所string必須、有効boolean必須/既定true、利用者×曜日一意 | schema・model specで必須/列挙/範囲/一意を照合。個別弁当参照に置き換えない | [LET-38] |
| D-009 | p.10 / 評価 | 注文参照必須/一意、評価integer必須/1〜5、コメントtext | schema・model specで二重投稿・0/6点を拒否。受取済み条件を確認 | [LET-37]・[LET-70] |

## 品質・提出・運用

| 要件ID | PDF出典 | 条件 | 確認方法・提出証拠 | 対応チケット |
|---|---|---|---|---|
| Q-001 | p.1 / 基本条件 | 制限30時間、何に何時間使ったかを同時提出 | 当初の課題条件。前提の変更に伴い、現在の運用では作業時間の記録と集計を終了 | [LET-20]・[LET-47]・[LET-48] |
| Q-002 | p.1・3 / 提出物 | GitHubリポジトリURLを提出 | 採点者がソースを参照できることを第三者視点で確認 | [LET-21]・[LET-46]・[LET-47] |
| Q-003 | p.1・10 / 稼働環境 | 動作確認できる本番URLを提出 | 公開URLで主要シナリオを確認。再デプロイ後もDB・画像を保持 | [LET-22]・[LET-24]・[LET-27]・[LET-46]・[LET-47] |
| Q-004 | p.1・10 / アカウント | 管理者・利用者のテストアカウント各1件を用意し伝える | 各アカウントで本番ログインし、それぞれの権限で操作できる | [LET-28]・[LET-44]・[LET-47] |
| Q-005 | p.1・10 / シード | 弁当・エリア・献立・定期設定を投入、確認期間の献立は全4タイプ | 本番画面とシード内容を照合し、注文・生成を試せる状態にする | [LET-17]・[LET-44] |
| Q-006 | p.1・10 / README | セットアップ手順とテストアカウントを記載 | READMEだけで別環境から起動し、提出アカウントでログインできる | [LET-45]・[LET-46] |
| Q-007 | p.1 / 機能・入力堅牢性 | 業務ルール準拠、異常系・境界の拒否 | 本表の各B/D条件をmodel/system specと操作確認で照合 | [LET-12]・[LET-25]・[LET-26]〜[LET-43]・[LET-46] |
| Q-008 | p.1 / UI/UX | モバイル対応、崩れなし、デザイン原則と入力堅牢性 | 各スライスでPC/モバイルの入力・エラー回復・主要導線を確認し証跡を残す | [LET-26]〜[LET-43]・[LET-46]・[LET-50]・[LET-57]・[LET-58]・[LET-60]・[LET-61]・[LET-62]・[LET-67] |
| Q-009 | p.1 / テスト | system specおよびmodel specを実装 | 両種のspecが存在し成功。service/requestだけで代替完了にしない | [LET-12]・[LET-23]・[LET-25]・[LET-26]〜[LET-43]・[LET-46]・[LET-68] |
| Q-010 | p.1 / 説明責任 | 全コードの判断理由と代替案の検討有無を説明可能 | ADRとREADMEを参照し、コード・業務ルール・AI利用を候補者本人が説明できる | [LET-5]〜[LET-19]・[LET-45]・[LET-48] |
| Q-011 | p.3 / 概要 | リファクタリングを終えた状態で提出 | 各スライスで整理を終え、全spec成功。最終監査で説明困難な実装を残さない | [LET-26]〜[LET-43]・[LET-46]・[LET-62]・[LET-68] |

## 対象外・任意・参考条件

| 要件ID | PDF出典 | 項目 | 扱い | 対応・確認チケット |
|---|---|---|---|---|
| X-001 | p.10 / 6 | 配達時刻指定 | 対象外 | [LET-46] |
| X-002 | p.10 / 6 | 配達時の備考入力 | 対象外 | [LET-46] |
| X-003 | p.11 / 6 | オンライン決済、請求書そのものの発行・出力 | 対象外。月別請求額の表示F-035は必須 | [LET-43]・[LET-46] |
| X-004 | p.11 / 6 | 利用者の削除・退会 | 対象外 | [LET-46] |
| X-005 | p.11 / 6 | 定期設定の削除 | 実装しない。F-015の無効化で代替 | [LET-38]・[LET-46] |
| X-006 | p.11 / 6 | メール・アプリ内・プッシュ等の通知全般 | 対象外 | [LET-46] |
| X-007 | p.11 / 6 | 定期生成が提供数上限を超えた際の警告 | 対象外。上限を超えて生成するB-010は必須 | [LET-39]・[LET-46] |
| X-008 | p.11 / 6 | cron・ジョブによる定期注文自動生成 | 対象外。F-028の管理画面手動実行で代替 | [LET-39]・[LET-46] |
| X-009 | p.4 / 1-4 | マイページの追加機能（アカウント編集等） | 任意。使いやすさを考えて判断 | [LET-35] |
| X-010 | p.7 / 3-8 | 未登録日検知画面、一括献立登録 | 任意。通常登録・4タイプの運用はB-034 | [LET-30]・[LET-44] |
| X-011 | p.1〜2 / 制約のない事項 | AI・他リポジトリ参照・他者相談 | 許容事項。AIツールは本人契約で用意。相談は評価担当の親方以外。追加機能の要件ではない | [LET-45]（説明責任の整理） |
| X-012 | p.2 / 判定の流れ | シナリオベース自動採点→技術面談 | 背景情報。採点シナリオ自体は未提示。本表の手順は公式採点シナリオではない | [LET-46]・[LET-47] |

## 解釈・確認上の注意

1. **10:00ちょうど**：11月25日に本人が日本時間10:00:00から締切と決定した。[ADR 0023](../adr/0023-order-cutoff-in-japan.md)・[LET-18]。
2. **4タイプ運用**: 4タイプを揃えるのは登録運用と提出シードの条件。献立1件ごとの登録時に4件同時登録を強制する仕様ではない。
3. **手動注文の土日**: PDFが明示する土日制限は定期設定・定期生成について。手動注文の土日禁止は本表で追加しない。
4. **画面で証明できない条件**: DB制約、パスワードのハッシュ、税率の一元化等はコード・schema・specの確認を併用する。時刻境界は固定時刻のspecと確認データを用い、提出本番に時計変更機能を必須追加しない。
5. **並行アクセス**: 同時実行で仕様を破らない保証は実装の堅牢性として[LET-19]・[LET-34]・[LET-36]・[LET-40]で確認する。PDFに別の競合要件が追加されたという扱いにはしない。

## 実装後の証跡

仕様の正本はPDF、進捗状態の正本はLinear。この表の要件IDを、担当チケットのテスト結果と本番確認コメントに記載する。ひとつのチケットに複数要件がある場合も、各IDの充足を確認してから完了にする。

以下の表に確認結果を追記する。初版以降の検証結果を、確認した範囲を限定して記載する。要件をまとめて確認したときは複数IDを一行に記載してよい。

| 要件ID | 開発環境の結果・specパス | 本番の操作・URL・結果 | 確認日・対象コミット | 証跡を記載したLinearコメント |
|---|---|---|---|---|
| Q-009・Q-011、F-013〜016・F-028〜029（テスト構成） | `spec/models/recurring_order_generation_spec.rb`、`spec/requests/admin/recurring_order_generations_spec.rb`、`spec/system/recurring_orders_spec.rb` など。設定から注文履歴への反映、無効化、再生成時の件数と理由を分けて確認。全RSpec 310件成功、うちsystem 49件。RuboCop違反なし | 本番動作の変更なし。ローカルで確認 | 2026-12-13 / LET-68 | [LET-68] |
| F-004〜006（閲覧）・F-023・Q-008 | spec/system/customer_menus_spec.rb、spec/requests/daily_menus_spec.rb。提供日・タイプの絞り込み、詳細、非販売と認可、PC・スマホの表と画像を確認。開発環境でも登録後のマイページから詳細に到達 | 本番反映前。注文後の残数はLET-34、評価投稿後の平均・一覧はLET-37、注文への導線はLET-33で確認 | 2026-11-23 / LET-31 | [LET-31] |
| D-004〜006・F-027・B-031（献立参照時） | spec/models/{bento,delivery_area,daily_menu,menu_concurrency}_spec.rb。弁当タイプは弁当だけに保存。別接続で同日の同タイプ登録・タイプ変更の競合を検証。価格・提供数上限・郵便番号・参照中の弁当の削除制限も確認 | 本番未確認。管理画面の操作はLET-30、注文を含む残数計算はLET-34で確認 | 2026-11-23 / LET-29 | [LET-29] |
| F-022・D-004・B-031・Q-011（弁当の保存と削除） | `spec/models/bento_spec.rb`、`spec/requests/admin/bentos_spec.rb`。弁当名が空のときの422応答、不正な添付を拒んだときの元画像の保持、献立が参照する弁当の削除拒否を確認。コントローラーのTODOを3箇所解消。全RSpec 342例が成功。RuboCopは213ファイルで指摘なし。 | 本番未反映・未確認 | 2026-12-15 / ローカル | [LET-30]・[LET-63](https://linear.app/lettuce222/issue/LET-63) |
| Q-003（基盤部分） | health_spec、storage_round_trip_spec、home system specを含む6例成功 | https://hirudoki.onrender.com/ と/upが200、PC/モバイル表示・DB/画像書込み確認 | 2026-11-16 / 7263c9e | LET-23・LET-24・LET-27の検証記録。業務の主要シナリオは未実装 |
| Q-003・Q-011（Puma） | Puma 8.1.4で `RAILS_MAX_THREADS` が未設定・3・7の各場合に変更前後の最小・最大スレッド数、ポート、PIDファイルが一致。テスト環境で起動し `/up` が200 | 変更前の `9765fa8` で `/up` が200。変更後の起動はマージ後に確認 | 2026-12-12 / 本番反映前 | [LET-55](https://linear.app/lettuce222/issue/LET-55) |
| Q-007・Q-009（基盤部分） | DB不通時503、Active Storage往復のmodel spec、PC/モバイルsystem spec。CIで意図したRed→Green | /up200。業務モデルの検証は各後続スライスで追加 | 2026-11-16 / 7263c9e | LET-11・LET-25。CI 43839858719→43840809678 |
| Q-003・Q-009・Q-011（ヘルスチェック） | `spec/models/database_health_check_spec.rb` と `spec/requests/health_spec.rb` の6例が成功。接続取得・SQL実行の失敗と、正常時200・異常時503を確認 | 変更前の `9765fa8` で [本番の /up](https://hirudoki.onrender.com/up) が200 | 2026-12-12 / 本番反映前 | [LET-52](https://linear.app/lettuce222/issue/LET-52) |
| Q-008（トップ画面のみ） | PC1280×900・モバイル390×844のsystem spec | 本番でも同サイズで表示し、横はみ出しなし | 2026-11-16 / 7263c9e | LET-23。その他の画面は未実装 |
| Q-003（DB/画像永続化部分） | 保存と読み戻しのテスト（現在は `spec/requests/admin/bentos_spec.rb`）、script/storage-smoke.rb | 初回配置→pre-deploy失敗→自動再デプロイ後も同じblob ID/key/SHA256、画像と/upは200 | 2026-11-16 / 7263c9e→0882537 | LET-13・LET-24・LET-27。詳細はdocs/testing/walking-skeleton.md |
| Q-003・Q-011（pre-deploy） | `bin/render-pre-deploy.sh` の `bash -n` が成功。テスト用の `bin/rails` で `db:migrate` の呼び出しと終了コード0・42の引き継ぎを確認 | Renderに一時フラグの登録なし。通常デプロイはマージ後に確認 | 2026-12-12 / 本番反映前 | [LET-53](https://linear.app/lettuce222/issue/LET-53) |
| Q-008・Q-009（ホームのアクセシビリティ） | `spec/system/home_spec.rb`でPC・モバイルにaxeを実行。言語未指定で両方失敗し、修正後はChrome 158で全20例成功 | 本番反映前 | 2026-11-19 / ローカル | [LET-25の検証記録](https://linear.app/lettuce222/issue/LET-25#comment-d61b2737-2aef-4e32-962a-f5191b629164) |
| F-001・F-002（一意性）・D-002 | spec/models/registration_invitation_spec.rb、spec/requests/registration_invitations_spec.rb、spec/requests/registrations_spec.rb、spec/system/registration_spec.rb。確認メール経由の登録、旧URLの失効、必須項目の修正、登録直後のセッションを確認 | 本人が迷惑メールフォルダで確認メールを受信し、リンクから登録を完了してマイページを表示 | 2026-11-19 / 448b26a | [LET-26の本番確認](https://linear.app/lettuce222/issue/LET-26#comment-702ab9df-3c6e-4774-bcf4-11719155450c) |
| F-001・F-002・Q-007・Q-011（確認メールの申請） | `spec/models/registration_invitation_spec.rb` と `spec/requests/registration_invitations_spec.rb` で、不正な入力への422応答、登録済みアドレスへの送信抑止、再送間隔、再送失敗後のリンクの有効性を確認。全RSpec 346例が成功し、RuboCopは213ファイルで指摘なし。 | 本番未反映・未確認 | 2026-12-16 / ローカル | [LET-26]・[LET-63](https://linear.app/lettuce222/issue/LET-63) |
| F-004〜005・F-007・F-023・B-001〜002・B-024・Q-008 | `spec/models/daily_menu_spec.rb`、`spec/requests/daily_menus_spec.rb`、`spec/requests/daily_menus/orders_spec.rb`、`spec/system/customer_menus_spec.rb`、`spec/system/manual_orders_spec.rb` で日本時間の受付開始と締切、絞り込み、ページ送り、売り切れ、販売停止後の注文拒否と一覧への復帰を確認。`spec/requests/orders/reviews_spec.rb` で締切後の評価投稿を確認。受付終了後の評価閲覧は [LET-70] に記録。PC・スマートフォンを含む全RSpec 269件成功 | 本番未反映・未確認 | 2026-12-13 / [PR #73](https://github.com/Lettuce222/hirudoki/pull/73) | [LET-60] |
| F-007・F-013〜015・Q-011（モデル名の省略を解消） | `spec/rubocop/cop/hirudoki/controller_setters_spec.rb` と `spec/rubocop/cop/hirudoki/model_variable_name_spec.rb` で取得メソッド、変数、引数、RSpec のヘルパー名の省略を検出できることを確認した。`spec/requests/daily_menus/orders_spec.rb`、`spec/requests/recurring_order_settings_spec.rb` を含む全RSpec 327件が成功し、RuboCop は ERB を含む213ファイルで指摘なし。 | 本番未反映・未確認 | 2026-12-14 / ローカル | [LET-70] |
| F-007・F-018・F-021・Q-011（コントローラの継承と親リソースの取得） | `spec/rubocop/cop/hirudoki/controller_base_spec.rb` で利用者側と管理者側の継承先を確認した。`spec/requests/daily_menus/orders_spec.rb`、`spec/requests/orders/cancellation_spec.rb`、`spec/requests/orders/reviews_spec.rb` で未ログイン時の転送、他の利用者の注文への操作拒否、注文と評価のフォームのキャッシュ制御を確認した。全RSpec 320件が成功した。 | 本番未反映・未確認 | 2026-12-14 / [PR #75](https://github.com/Lettuce222/hirudoki/pull/75) | [LET-70] |
| F-007・F-012・F-017〜018（注文の作成と変更） | `spec/routing/daily_menus_spec.rb` で注文手続きと注文確定のURL、`daily_menu_id`、移動先を確認した。`spec/requests/daily_menus/orders_spec.rb` と `spec/requests/orders_spec.rb` で新規注文と既存注文の認証、入力、保存を確認した。関連21件と全RSpec 317件が成功した。 | 本番未反映・未確認 | 2026-12-13 / [PR #75](https://github.com/Lettuce222/hirudoki/pull/75) | [LET-70] |
| F-018・F-021（注文配下の操作） | `spec/routing/orders_spec.rb` で既存のURLと注文IDが注文配下のコントローラに渡ることを確認した。`spec/requests/orders/cancellation_spec.rb` と `spec/requests/orders/reviews_spec.rb` で本人の注文に限ったキャンセルと評価投稿を確認した。関連12件と全RSpec 315件が成功した。 | 本番未反映・未確認 | 2026-12-13 / [PR #75](https://github.com/Lettuce222/hirudoki/pull/75) | [LET-70] |
| F-006・F-021・D-009・Q-008 | `spec/models/bento_spec.rb` で提供日ごとの投稿数が異なる場合の平均と同名の別商品の除外を確認した。`spec/routing/daily_menus_spec.rb`、`spec/requests/daily_menus_spec.rb`、`spec/requests/bentos_spec.rb` で旧URLの廃止、注文先、評価の表示順を確認した。`spec/requests/orders/reviews_spec.rb`、`spec/system/customer_menus_spec.rb`、`spec/system/customer_order_history_spec.rb` で本人の受取済み注文への1回限りの投稿と、締切後の評価閲覧、次回提供分への反映を確認した。絞り込んだ一覧と注文詳細から弁当詳細を開き、どちらのパンくずからも絞り込みのない献立一覧へ戻れた。PCとスマートフォンを含むRSpec全315件が成功した。 | 本番未反映・未確認 | 2026-12-13 / [PR #75](https://github.com/Lettuce222/hirudoki/pull/75) | [LET-70] |
| F-021・F-027・D-006・D-009（注文の再読み込みと弁当の共有ロック） | `spec/models/review_spec.rb`、`spec/requests/orders/reviews_spec.rb` で表示後にキャンセルされた注文への評価拒否と入力エラー時のコメント保持を確認。`spec/models/daily_menu_spec.rb`、`spec/requests/admin/daily_menus_spec.rb` で弁当タイプの変更後や同時登録時も同日同タイプの重複を拒むことを確認。関連32例、全RSpec 344例が成功。RuboCopは213ファイルで指摘なし。 | 本番未反映・未確認 | 2026-12-15 / [PR #85](https://github.com/Lettuce222/hirudoki/pull/85) | [LET-37]・[LET-29] |
| F-021・D-009・Q-011（評価の同時投稿） | `spec/models/review_spec.rb`、`spec/requests/orders/reviews_spec.rb`。通常の二重投稿に「評価済み」と表示し、同時投稿では先に保存した評価だけが残ることを確認。全RSpec 341例が成功。RuboCopは213ファイルで指摘なし。 | 本番未反映・未確認 | 2026-12-15 / ローカル | [LET-19]・[LET-37] |
| F-001・F-002・Q-008（トップページの利用者登録とログイン） | `spec/requests/home_spec.rb`、`spec/system/home_spec.rb`、`spec/system/registration_spec.rb`、`spec/system/customer_menus_spec.rb`、`spec/system/customer_order_history_spec.rb`、`spec/system/manual_orders_spec.rb`、`spec/system/recurring_orders_spec.rb` の21件を含む全RSpec 259件成功。幅320・390・640・641・720・721・768・1280pxで横はみ出しなし。640px以下で主要ボタンが本文幅に広がり、720px以下で縦に並ぶ。幅390・1280pxで両入力画面への遷移を確認 | 本番反映前 | 2026-12-13 / ローカル | [LET-67] |
| F-001・F-002・Q-008（ログイン画面からの利用者登録） | `spec/system/registration_spec.rb`、`spec/system/user_sessions_spec.rb`、`spec/system/admin_sessions_spec.rb` の10件成功。PCとスマートフォンでログイン画面から登録用メールアドレスの入力画面に移動できることを確認。幅320・390・640・641・1280pxで横はみ出しがなく、ログインボタンの次にTabキーで「利用者登録」に移動できることも確認 | 本番反映前 | 2026-12-13 / ローカル | [LET-57] |
| F-001・Q-008（入力フォームの縦一列表示） | `spec/system/registration_spec.rb`、`spec/system/recurring_orders_spec.rb`、`spec/system/customer_menus_spec.rb`、`spec/system/customer_order_history_spec.rb`、`spec/system/admin/bentos_daily_menus_and_delivery_areas_spec.rb` を含む全RSpec 243件成功。16画面と利用者登録の入力エラー時の表示を幅390・640・641・1280pxで確認し、横はみ出しなし | 本番反映前 | 2026-12-12 / ローカル | [LET-58] |
| Q-003・Q-006・Q-011（Renderの環境変数） | `render.yaml` が公開スキーマに適合。ローカルで本番設定を読み込み、ログ出力先の環境変数がなくても標準出力に記録されることを確認 | Renderでメール用3項目と明示的なログ設定のキーを確認。同期後の設定とログは未確認 | 2026-12-12 / 本番反映前 | [LET-56](https://linear.app/lettuce222/issue/LET-56) |
| F-002・Q-008（利用者のアカウントメニュー） | `spec/system/user_sessions_spec.rb` でPCとスマートフォンのマイページへの移動、献立一覧からのログアウト、再訪時のログイン画面への転送、キーボード操作とメニュー表示時のaxe検査を確認した。`spec/button_labels_spec.rb` でボタンの文言を確認した。関連15件と全RSpec 341件が成功した。 | 本番未反映・未確認 | 2026-12-14 / LET-61 | [LET-61] |
| F-002・F-003・Q-008・Q-011（認証とログイン後の復帰） | `spec/system/user_sessions_spec.rb` と `spec/system/admin_sessions_spec.rb` で、PCとスマートフォンの未ログイン通知、マイページへの復帰、利用者と管理者それぞれのクエリ付きURLへの復帰を確認した。`spec/requests/admin/sessions_spec.rb` で管理者の既定の遷移先、`spec/requests/daily_menus/orders_spec.rb` で未ログイン時に注文を作成せず送信先も保存しないことを確認した。認証関連の89件が成功した。 | 本番未反映・未確認 | 2026-12-14 / ローカル | [LET-62] |
| F-002・F-003・Q-011（画面のキャッシュ制御） | `spec/requests/home_spec.rb` で HTTP と Turbo のキャッシュ制御を確認した。`spec/requests/user_sessions_spec.rb`、`spec/requests/admin/sessions_spec.rb`、`spec/requests/admin/top_spec.rb`、`spec/requests/registrations_spec.rb` で両方のログイン画面、管理画面、登録画面のヘッダーを確認した。関連50件と全 RSpec 337件が成功した。 | 本番未反映・未確認 | 2026-12-14 / ローカル | [LET-62] |
| F-002（再ログイン） | spec/system/user_sessions_spec.rb。PC・スマートフォンで誤入力からの再試行、マイページへの再ログイン、ログアウト後のアクセス制限を確認。全42例成功 | 本番反映後に操作確認 | 2026-11-23 / 利用者セッションPR | [LET-26] |
| F-003・D-003・Q-004（管理者の認証部分） | spec/models/administrator_spec.rb、spec/requests/admin/top_spec.rb、spec/requests/admin/sessions_spec.rb、spec/requests/profiles_spec.rb、spec/system/admin_sessions_spec.rb。シードの再実行、別利用者・管理者の権限、PCとスマートフォンのログインとログアウトを確認。全51例成功 | 本番のシード管理者による確認はマージ後 | 2026-11-23 / 管理者認証PR | [LET-15]・[LET-28] |
| F-022〜027・B-031（献立参照時）・D-004〜006 | `spec/requests/admin/bentos_spec.rb`、`spec/requests/admin/daily_menus_spec.rb`、`spec/requests/admin/delivery_areas_spec.rb` と `spec/system/admin/bentos_daily_menus_and_delivery_areas_spec.rb`。管理者が弁当・配達エリア・日別献立を管理できること、既存画像の保持、重複登録と参照中の削除拒否を確認。PC・スマートフォンの操作とaxeに合格 | 本番反映後に確認。注文・定期設定を参照する削除制限はLET-34・LET-38で確認 | 2026-11-23 / LET-30 | [LET-30] |
| F-026・D-006・B-032・Q-011（日別献立の登録・更新・削除） | `spec/models/daily_menu_spec.rb` と `spec/requests/admin/daily_menus_spec.rb` で同日同タイプの重複、削除済みの弁当を選んだときの422応答、注文履歴がある献立の削除拒否を確認。関連22例を含む全RSpec 343例が成功。RuboCopは213ファイルで指摘なし。日別献立のTODOを5箇所解消。 | 本番未反映・未確認 | 2026-12-15 / ローカル | [LET-30]・[LET-63](https://linear.app/lettuce222/issue/LET-63) |
| F-002・F-003・D-003・Q-004（認証） | 利用者・管理者のrequest/system spec | 本番の専用2アカウントで双方のログインとログアウトに成功。管理者だけで/profile、利用者だけで/admin/daily_menusを開くとリダイレクト | 2026-11-25 / b1751ff | [LET-26]・[LET-28] |
| F-004〜006（閲覧）・F-022・F-025〜027（登録） | 管理・利用者のsystem spec | 管理画面で画像付き和食弁当・11月27日の献立・配達エリアを登録。利用者が日付とタイプで絞り込み、詳細の画像と残数12個を確認 | 2026-11-25 / b1751ff | [LET-30]・[LET-31] |
| F-005（注文後の残数）・F-007〜012・D-006（残数算出）・D-007（手動注文）・B-001〜002（手動注文）・B-004〜006・B-020〜028（手動） | spec/models/order_spec.rb、spec/requests/daily_menus/orders_spec.rb、spec/system/manual_orders_spec.rbと [CI全4件](https://github.com/Lettuce222/hirudoki/actions/runs/45604797262)。税込額、締切、競合、直近住所、マイページへの反映を検証 | [Renderデプロイ](https://dashboard.render.com/web/srv-dbtcth0ae00c73acmsm0/deploys/dep-dc3cdfk9v7es73ftuc80)後、テスト利用者が1個を注文し、マイページに注文済・税込702円・指定の配達先が表示された。献立一覧と詳細の残数は12個から11個に減った。定期注文との合算はLET-39、注文の変更とキャンセルはLET-36で確認 | 2026-11-25 / 1e7b285 | [LET-32]・[LET-33]・[LET-34] |
| F-006（評価）・F-016〜021・B-001〜002・Q-008 | `spec/system/customer_order_history_spec.rb` でPC・スマートフォンから定期注文の個数変更、確認ダイアログでの中止とキャンセル確定、残数の回復、受取済み注文の評価投稿と献立詳細への反映を確認。`spec/requests/orders_spec.rb`、`spec/requests/orders/cancellation_spec.rb`、`spec/requests/orders/reviews_spec.rb` で本人の注文に限定すること、締切、入力不正、二重投稿を確認。全RSpec 231件成功 | [監査時の本番](https://dashboard.render.com/web/srv-dbtcth0ae00c73acmsm0/deploys/dep-dc3uva0ae00c73cupsbg)では履歴から詳細・操作に進めず、献立詳細は空の評価表示。修正後の操作確認は本番反映後 | 2026-11-26 / e41106bを監査 | [LET-35]・[LET-36]・[LET-37] |
| B-031〜033（注文参照時） | `spec/requests/admin/bentos_spec.rb`、`spec/requests/admin/daily_menus_spec.rb`、`spec/requests/admin/delivery_areas_spec.rb`。キャンセル済み注文だけが残る場合も弁当・献立・配達エリアの削除を拒否する。分割後の全RSpecは129件成功 | 注文参照時の削除制限は本番未確認 | 2026-11-25 / LET-34 | [LET-34] |
| F-022・F-025〜027・B-031〜033（管理画面の保存・削除） | `spec/requests/admin/bentos_spec.rb`、`spec/requests/admin/daily_menus_spec.rb`、`spec/requests/admin/delivery_areas_spec.rb` を含む全RSpec 202例成功。献立・注文履歴・定期注文設定による削除制限の案内と、理由が不明な場合の表示を確認 | 本番反映前 | 2026-11-26 / ローカル | [LET-30] |
| F-030・B-030（状態変更） | `spec/requests/admin/orders_spec.rb`、`spec/models/order_spec.rb`、`spec/system/admin/order_operations_spec.rb`。一覧・詳細、認可、締切後のキャンセル、残数と評価可否の更新を確認 | 本番未確認。定期注文の表示確認はLET-39の反映後 | 2026-11-26 / PR #29 | [LET-41] |
| F-031〜033 | `spec/requests/admin/production_and_delivery_lists_spec.rb`、`spec/models/order_spec.rb`、`spec/system/admin/order_operations_spec.rb`。提供日別の製造数と配達先、キャンセル除外、0件の日を確認 | 本番未確認 | 2026-11-26 / PR #29 | [LET-42] |
| F-034〜035・B-029〜030（請求） | `spec/requests/admin/users_spec.rb`、`spec/models/user_spec.rb`、`spec/system/admin/order_operations_spec.rb`。一覧・詳細、提供月ごとの保存済み金額の合算、締切後のキャンセル除外を確認 | 本番未確認 | 2026-11-26 / PR #29 | [LET-43] |
| F-013〜014（設定のモデル）・B-033（定期設定参照時）・D-008 | `spec/models/recurring_order_setting_spec.rb`。曜日の一意性、タイプと数量、無効エリアを選べないこと、無効化した設定が参照するエリアの削除制限を確認 | 本番未確認。定期設定の画面操作はLET-38で確認 | 2026-11-25 / LET-38 | [LET-38] |
| B-005・B-007〜019・B-020（定期注文）・D-007（生成元） | `spec/models/recurring_order_generation_spec.rb`。受付期間、販売状況と残数、注文時の金額、理由付きスキップ、同日3個の制限、キャンセル後の再実行と同時実行を確認。全124例成功 | 本番未確認。管理画面での生成と結果はLET-39・LET-40で確認 | 2026-11-25 / LET-39・LET-40 | [LET-39]・[LET-40] |
| F-013〜015・F-016（マイページへの表示）・F-028〜029・B-007〜008・B-012・B-016 | `spec/requests/recurring_order_settings_spec.rb`、`spec/requests/admin/recurring_order_generations_spec.rb`、`spec/system/recurring_orders_spec.rb`。曜日別設定の登録と無効化、提供日指定、生成・スキップ件数と利用者名・理由、同日の再実行、注文履歴への反映を確認。PC・スマートフォンでaxe検証 | 本番反映前 | 2026-11-26 / PR #30 | [LET-38]・[LET-39]・[LET-40] |
| F-013〜015・Q-008（定期注文設定の表示） | `spec/system/recurring_orders_spec.rb`。PCで幅900px以上の一覧と2列フォーム、スマートフォンで横にはみ出さない一覧と1列フォームを確認。登録・編集とaxeを含む全RSpec 200例成功。本番用アセットの生成を確認 | 本番反映前 | 2026-11-26 / LET-38 | [LET-38] |
| Q-008（利用者・管理者の画面共通化） | 隔離した開発環境でログインと登録を含む29画面をPC（1280×900）とスマートフォン（390×844）で表示し、共通のページ枠、横はみ出し、axeを確認。既存のsystem specによる登録・注文・管理操作を含む全RSpec 201例成功。`spec/system/user_sessions_spec.rb`で端末のダーク配色でも入力欄が白いことを確認 | 本番反映前。本番用アセットの生成は確認済み | 2026-11-26 / LET-50 | [LET-50] |
| F-002（ログイン後）・F-004〜005（献立一覧）・F-007・F-012・F-013（定期注文設定への導線）・Q-008 | 2026年11月26日に開発プレビューの第4版を承認。PC・スマートフォンでログインから献立一覧、行末の「注文手続き」、マイページの注文履歴までを確認。20件ごとのページ送りと絞り込みの維持、管理画面の削除確認を検証。`spec/system/user_sessions_spec.rb`、`spec/system/manual_orders_spec.rb`、`spec/requests/daily_menus_spec.rb`、`spec/system/admin/bentos_daily_menus_and_delivery_areas_spec.rb`を含む最新mainの取り込み後に全RSpec 205件成功 | 本番反映前 | 2026-11-26 / PR #35 | [LET-33]・[LET-50] |
| F-003・Q-004（管理画面トップの命名変更） | `spec/requests/admin/top_spec.rb` と `spec/system/admin_sessions_spec.rb` を含む全RSpec 200例成功。管理者のログイン後表示と、未ログイン・利用者のアクセス制限を確認 | 本番反映前 | 2026-11-26 / ローカル | [LET-28] |
| F-002・F-004〜005・F-007（注文フォームまで）・F-013・F-022〜026・Q-008 | 全RSpec 205件成功。ログインと一覧からの注文導線、ページ送り、管理側の削除確認をPC・スマートフォンで検証。[mainのCI](https://github.com/Lettuce222/hirudoki/actions/runs/45784409783) | [Renderで公開](https://dashboard.render.com/web/srv-dbtcth0ae00c73acmsm0/deploys/dep-dc3uva0ae00c73cupsbg)。既存の確認用利用者で献立から注文フォーム、定期注文設定、マイページへの移動を確認。管理側は一覧5画面、編集3画面の削除ボタンの位置と確認文言、販売中チェックボックスを確認 | 2026-11-26 / e41106b | [LET-33]・[LET-50] |
| F-030〜035・B-029〜030 | `spec/requests/admin/orders_spec.rb`、`spec/requests/admin/production_and_delivery_lists_spec.rb`、`spec/requests/admin/users_spec.rb`、`spec/system/admin/order_operations_spec.rb` | スマートフォン幅で、注文一覧と配達リストの非キャンセル注文、配達明細の弁当別個数と製造数が一致。確認用利用者の提供月の注文詳細を合算し、月別請求表示と一致 | 2026-11-26 / e41106b | [LET-41]・[LET-42]・[LET-43] |
| F-006（評価表示）・F-016〜021 | 既存model specに注文変更・キャンセル・評価の検証がある。PDFを再照合し、利用者の履歴詳細と操作、献立詳細の評価集計への画面導線が不足していることを確認 | 確認用利用者のマイページでは注文履歴が1件表示され、詳細リンクや変更・キャンセル・評価の操作が見つからなかった。献立詳細の評価表示は固定の空表示。本番の再確認は画面実装後 | 2026-11-26 / e41106b | [LET-35]・[LET-36]・[LET-37] |
| B-034・Q-004〜006 | `spec/demo_seed_spec.rb` を含む全RSpec 208件成功。空の開発DBに確認用シードを2回実行し、60献立、弁当8品、定期設定5件、2役割のアカウント、画像の読み戻しを確認 | 既存の確認用アカウントで両役割のログインに成功。確認時点の本番は和食の献立1件、有効な配達エリア1件、確認用利用者の定期設定0件。シードの投入と再確認はレビュー後 | 2026-11-26 / 本番 e41106b | [LET-44]・[LET-45]・[LET-46] |
| Q-010・Q-011（例外処理の責務） | `spec/rubocop/cop/hirudoki/controller_active_record_rescue_spec.rb` の6例を含むCopの全48例が成功。旧HealthControllerは1件、モデルへの移動後は0件。`RecordNotFound` を含む19件を既存6ファイルの16行で一時許可 | 静的解析のみ。本番での動作変更なし | 2026-12-12 | [LET-63](https://linear.app/lettuce222/issue/LET-63) |
| F-025・D-005・B-033・Q-010・Q-011（配達エリアの競合） | `spec/models/delivery_area_spec.rb`、`spec/requests/admin/delivery_areas_spec.rb`、`spec/models/recurring_order_setting_spec.rb`。登録・更新で郵便番号の重複を拒み、注文履歴や定期注文設定が参照する配達エリアを削除できないことを確認。コントローラーのTODOを3箇所解消。全RSpec 343例が成功。RuboCopは213ファイルで指摘なし。 | 本番未反映・未確認 | 2026-12-15 / ローカル | [LET-30]・[LET-63](https://linear.app/lettuce222/issue/LET-63) |
| D-007・F-017・F-030 | `spec/models/order_spec.rb`、`spec/requests/admin/orders_spec.rb`、`spec/system/manual_orders_spec.rb`、`spec/system/customer_order_history_spec.rb`、`spec/system/admin/order_operations_spec.rb` を含む全258件成功。3状態の移行・復元と、翻訳だけを「注文済み」に変えた際の4画面への反映を確認 | 本番未反映・未検証 | 2026-12-13 / LET-69 | [LET-69](https://linear.app/lettuce222/issue/LET-69#comment-9091bf19-4ad7-45b8-951c-8f9606305c23) |

### 2026年11月26日の提出前確認

前の表には、各確認時点の本番反映状況を記録している。以下は本番で稼働中のアプリ `21a5136` に対する確認結果。

| 要件ID | 開発環境の結果・specパス | 本番の操作・結果 | 対象コミット | Linear |
|---|---|---|---|---|
| B-034・Q-004〜006 | `spec/demo_seed_spec.rb` が成功。空のPostgreSQLにREADMEの手順でセットアップし、デモシードを2回実行。60件の献立と2役割の認証情報を確認 | 既存の両アカウントでログインし、管理画面と利用者の定期設定画面から不足分を登録。11月26日〜12月10日の各日に販売中の4タイプが揃い、弁当9品・有効エリア3件・有効な定期設定5件を確認 | `21a5136` | [LET-44]・[LET-45]・[LET-46] |
| F-007・F-012・F-017〜020・F-031〜035・B-005・B-029〜030 | `spec/system/manual_orders_spec.rb`、`spec/system/customer_order_history_spec.rb`、`spec/system/admin/order_operations_spec.rb` が成功 | スマートフォン幅で確認用注文を作成し、履歴から1個を2個に変更。管理画面で製造数・配達明細・請求増額を照合。利用者のキャンセル後に残数・請求額が元に戻り、配達明細から除かれた | `21a5136` | [LET-33]・[LET-35]・[LET-36]・[LET-42]・[LET-43] |
| F-006・F-021 | `spec/models/review_spec.rb`、`spec/requests/orders/reviews_spec.rb`、`spec/system/customer_order_history_spec.rb` が成功。受取済みの条件、二重投稿の拒否、投稿後の評価一覧と平均を確認 | 献立詳細の評価欄を表示。評価投稿と平均の変化はsystem specで確認 | `21a5136` | [LET-37] |
| F-013〜016・F-028〜029・B-007〜019 | `spec/models/recurring_order_generation_spec.rb`、`spec/requests/admin/recurring_order_generations_spec.rb`、`spec/system/recurring_orders_spec.rb` が成功。平日の生成、再実行と理由付きスキップ、マイページへの反映を確認 | 確認用利用者の有効な定期設定を5件確認。管理画面で日曜を指定して生成0件・スキップ0件を確認。平日の生成と再実行は隔離したテストDBで確認 | `21a5136` | [LET-38]・[LET-39]・[LET-40] |
| B-026・D-001・Q-003 | `spec/models/daily_menu_spec.rb` で提供日変更時の同日上限、`spec/design_rules_spec.rb` でアプリ管理テーブルの日時を確認 | 日別献立の提供日編集フォームを表示。DBを含む `/up` が200。日時追加マイグレーションの完了と既存弁当画像の移行前後のSHA-256一致を確認 | [Renderで稼働中の `21a5136`](https://dashboard.render.com/web/srv-dbtcth0ae00c73acmsm0/deploys/dep-dc40k3t9el5s73arks1g) | [LET-30]・[LET-46] |
| Q-007〜011 | クリーン環境で全RSpec 238件が成功。RuboCopは155ファイルで指摘0件。Brakemanの警告は0件。[GitHub Actions](https://github.com/Lettuce222/hirudoki/actions/runs/45801593885) | PC幅の管理画面とスマートフォン幅の利用者画面で、上記の主要操作を確認 | `21a5136` | [LET-45]・[LET-46] |
| F-005・F-006・F-024・Q-005 | `spec/demo_seed_spec.rb` で確認用の弁当8品の画像登録と、再実行時に既存画像を保持することを検証。開発DBで全8枚を読み戻した | 未登録の7品に画像を登録。管理画面で9品、利用者の献立一覧・詳細で確認用8品の画像を読み込み、既存の焼き鮭の写真は登録前後で同じ内容だった | 2026-11-26 / 画像登録とシード更新 | [LET-27]・[LET-44] |

## チケット索引

一覧の状態をここに複製しない。最新状態はリンク先を参照する。

| チケット | 作業 |
|---|---|
| [LET-5] | [Decision] ERB・Hotwire・Tailwind CSSを採用する |
| [LET-6] | [Decision] 本番稼働可能な縦方向のスライスで開発する |
| [LET-7] | [Decision] ホスティング基盤としてRenderを採用する |
| [LET-8] | [Decision] Railsフルスタックを採用する |
| [LET-9] | [Decision] 利用者と管理者の認証にDeviseを採用する |
| [LET-10] | [Decision] 意思決定と進捗をLinearで管理する |
| [LET-11] | [Decision] CIと静的品質ゲートを確定する |
| [LET-12] | [Decision] RSpec・system spec・TDDのテスト構成を確定する |
| [LET-13] | [Decision] Renderへのデプロイ・マイグレーション・画像永続化方式を確定する |
| [LET-14] | [Decision] Ruby・Rails・PostgreSQLと依存バージョンを確定する |
| [LET-15] | [Decision] 利用者・管理者の認可境界を確定する |
| [LET-16] | [Decision] 業務ロジックとDB制約の責務分担を確定する |
| [LET-17] | [Decision] シードデータと提出用アカウントの再現戦略を確定する |
| [LET-18] | [Decision] 締切時刻・タイムゾーン・現在時刻の扱いを確定する |
| [LET-19] | [Decision] 在庫更新と定期注文生成の競合制御を確定する |
| [LET-20] | 作業時間ログと要件トレーサビリティ表を開始する |
| [LET-21] | 提出用GitHubリポジトリとアクセス方針を準備する |
| [LET-22] | Renderアカウント・課金・リージョンを準備する |
| [LET-23] | RailsアプリをPostgreSQL・RSpec・Hotwire・Tailwind構成で初期化する |
| [LET-24] | RenderへWalking Skeletonをデプロイする |
| [LET-25] | GitHub Actionsで品質ゲートを構築する |
| [LET-26] | 利用者登録・ログイン・ログアウトを完成させる |
| [LET-27] | Active Storage画像の本番永続化を検証する |
| [LET-28] | 管理者認証と利用者・管理者のアクセス境界を完成させる |
| [LET-29] | 弁当・配達エリア・日別献立のDB基盤を構築する |
| [LET-30] | 管理者の弁当・配達エリア・日別献立管理を完成させる |
| [LET-31] | 利用者の献立一覧・絞り込み・詳細を完成させる |
| [LET-32] | 注文のDB基盤・料金スナップショットを完成させる |
| [LET-33] | 利用者の手動注文フォームと直近住所初期値を完成させる |
| [LET-34] | 締切・提供日・数量・残数・同時注文制御を完成させる |
| [LET-35] | マイページの注文履歴・詳細を完成させる |
| [LET-36] | 締切前の注文個数変更・キャンセルを完成させる |
| [LET-37] | 受取済み注文への1回限りの評価を完成させる |
| [LET-38] | 曜日別の定期注文設定を完成させる |
| [LET-39] | 定期注文生成ユースケースを完成させる |
| [LET-40] | 定期注文生成の冪等性と結果画面を完成させる |
| [LET-41] | 管理者の注文一覧・詳細・状態変更を完成させる |
| [LET-42] | 日別の製造リスト・配達リストを完成させる |
| [LET-43] | 利用者一覧・詳細・月別請求額を完成させる |
| [LET-44] | 冪等な本番シードとテストアカウントを完成させる |
| [LET-45] | READMEと設計説明を提出可能な状態にする |
| [LET-46] | 要件トレーサビリティとクリーン環境・本番を最終監査する |
| [LET-47] | 作業ログを集計して提出・提出後確認を完了する |
| [LET-48] | [Decision] 作業時間を単一の壁時計で記録する |
| [LET-50] | 全画面をRails UIの共通部品に揃える |
| [LET-57] | 利用者ログイン画面から新規登録への導線を追加する |
| [LET-58] | 利用者登録フォームの入力項目を縦一列にする |
| [LET-60] | 利用者の注文対象一覧から受付期間外の献立を除外する |
| [LET-61] | 利用者画面のヘッダーにマイページ・ログアウトメニューを設置する |
| [LET-62] | 利用者と管理者の認証処理の書き方を揃える |
| [LET-67] | トップページの利用者登録とログインを並べる |
| [LET-68] | 検証する振る舞いに合わせてスペックの層とケースを分ける |
| [LET-69] | 注文状態の保存値を enum のキーに揃え、表示名を I18n で管理する |

[LET-5]: https://linear.app/lettuce222/issue/LET-5/decision-erbhotwiretailwind-cssを採用する
[LET-6]: https://linear.app/lettuce222/issue/LET-6/decision-本番稼働可能な縦方向のスライスで開発する
[LET-7]: https://linear.app/lettuce222/issue/LET-7/decision-ホスティング基盤としてrenderを採用する
[LET-8]: https://linear.app/lettuce222/issue/LET-8/decision-railsフルスタックを採用する
[LET-9]: https://linear.app/lettuce222/issue/LET-9/decision-利用者と管理者の認証にdeviseを採用する
[LET-10]: https://linear.app/lettuce222/issue/LET-10/decision-意思決定と進捗をlinearで管理する
[LET-11]: https://linear.app/lettuce222/issue/LET-11/decision-ciと静的品質ゲートを確定する
[LET-12]: https://linear.app/lettuce222/issue/LET-12/decision-rspecsystem-spectddのテスト構成を確定する
[LET-13]: https://linear.app/lettuce222/issue/LET-13/decision-renderへのデプロイマイグレーション画像永続化方式を確定する
[LET-14]: https://linear.app/lettuce222/issue/LET-14/decision-rubyrailspostgresqlと依存バージョンを確定する
[LET-15]: https://linear.app/lettuce222/issue/LET-15/decision-利用者管理者の認可境界を確定する
[LET-16]: https://linear.app/lettuce222/issue/LET-16/decision-業務ロジックとdb制約の責務分担を確定する
[LET-17]: https://linear.app/lettuce222/issue/LET-17/decision-シードデータと提出用アカウントの再現戦略を確定する
[LET-18]: https://linear.app/lettuce222/issue/LET-18/decision-締切時刻タイムゾーン現在時刻の扱いを確定する
[LET-19]: https://linear.app/lettuce222/issue/LET-19/decision-在庫更新と定期注文生成の競合制御を確定する
[LET-20]: https://linear.app/lettuce222/issue/LET-20/作業時間ログと要件トレーサビリティ表を開始する
[LET-21]: https://linear.app/lettuce222/issue/LET-21/提出用githubリポジトリとアクセス方針を準備する
[LET-22]: https://linear.app/lettuce222/issue/LET-22/renderアカウント課金リージョンを準備する
[LET-23]: https://linear.app/lettuce222/issue/LET-23/railsアプリをpostgresqlrspechotwiretailwind構成で初期化する
[LET-24]: https://linear.app/lettuce222/issue/LET-24/renderへwalking-skeletonをデプロイする
[LET-25]: https://linear.app/lettuce222/issue/LET-25/github-actionsで品質ゲートを構築する
[LET-26]: https://linear.app/lettuce222/issue/LET-26/利用者登録ログインログアウトを完成させる
[LET-27]: https://linear.app/lettuce222/issue/LET-27/active-storage画像の本番永続化を検証する
[LET-28]: https://linear.app/lettuce222/issue/LET-28/管理者認証と利用者管理者のアクセス境界を完成させる
[LET-29]: https://linear.app/lettuce222/issue/LET-29/弁当配達エリア日別献立のdb基盤を構築する
[LET-30]: https://linear.app/lettuce222/issue/LET-30/管理者の弁当配達エリア日別献立管理を完成させる
[LET-31]: https://linear.app/lettuce222/issue/LET-31/利用者の献立一覧絞り込み詳細を完成させる
[LET-32]: https://linear.app/lettuce222/issue/LET-32/注文のdb基盤料金スナップショットを完成させる
[LET-33]: https://linear.app/lettuce222/issue/LET-33/利用者の手動注文フォームと直近住所初期値を完成させる
[LET-34]: https://linear.app/lettuce222/issue/LET-34/締切提供日数量残数同時注文制御を完成させる
[LET-35]: https://linear.app/lettuce222/issue/LET-35/マイページの注文履歴詳細を完成させる
[LET-36]: https://linear.app/lettuce222/issue/LET-36/締切前の注文個数変更キャンセルを完成させる
[LET-37]: https://linear.app/lettuce222/issue/LET-37/受取済み注文への1回限りの評価を完成させる
[LET-38]: https://linear.app/lettuce222/issue/LET-38/曜日別の定期注文設定を完成させる
[LET-39]: https://linear.app/lettuce222/issue/LET-39/定期注文生成ユースケースを完成させる
[LET-40]: https://linear.app/lettuce222/issue/LET-40/定期注文生成の冪等性と結果画面を完成させる
[LET-41]: https://linear.app/lettuce222/issue/LET-41/管理者の注文一覧詳細状態変更を完成させる
[LET-42]: https://linear.app/lettuce222/issue/LET-42/日別の製造リスト配達リストを完成させる
[LET-43]: https://linear.app/lettuce222/issue/LET-43/利用者一覧詳細月別請求額を完成させる
[LET-44]: https://linear.app/lettuce222/issue/LET-44/冪等な本番シードとテストアカウントを完成させる
[LET-45]: https://linear.app/lettuce222/issue/LET-45/readmeと設計説明を提出可能な状態にする
[LET-46]: https://linear.app/lettuce222/issue/LET-46/要件トレーサビリティとクリーン環境本番を最終監査する
[LET-47]: https://linear.app/lettuce222/issue/LET-47/作業ログを集計して提出提出後確認を完了する
[LET-48]: https://linear.app/lettuce222/issue/LET-48/decision-作業時間を単一の壁時計で記録する
[LET-50]: https://linear.app/lettuce222/issue/LET-50
[LET-57]: https://linear.app/lettuce222/issue/LET-57
[LET-58]: https://linear.app/lettuce222/issue/LET-58
[LET-60]: https://linear.app/lettuce222/issue/LET-60
[LET-61]: https://linear.app/lettuce222/issue/LET-61
[LET-62]: https://linear.app/lettuce222/issue/LET-62
[LET-67]: https://linear.app/lettuce222/issue/LET-67
[LET-68]: https://linear.app/lettuce222/issue/LET-68
[LET-69]: https://linear.app/lettuce222/issue/LET-69
[LET-70]: https://linear.app/lettuce222/issue/LET-70
