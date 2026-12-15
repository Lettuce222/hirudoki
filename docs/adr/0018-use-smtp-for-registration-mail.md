# ADR 0018: 利用者登録の確認メールをBrevoのSMTPで送る

- Status: Accepted
- Date: 2026-11-19
- Linear: LET-26

登録前にメールアドレスを確認することは、PDFの登録要件に加えて本人が指定した。確認メールから氏名・電話番号・パスワードの入力へ進む。プロトタイプ第5版を本人が承認した。

本番はAction MailerからBrevoのSMTPリレーへSTARTTLSで接続する。送信元を確認したうえで、SMTPログインとキーをRenderの環境変数に置く。独自ドメインを用意していないため、受信者に表示される送信元がBrevoのアドレスに置き換わる場合がある。Resendも検討したが、任意の利用者へ配信するにはドメイン認証が必要になる。開発はファイル配送、テストはAction Mailerのテスト配送を使う。

再送間隔を1分、リンクの有効期限を30分とした。未確認の利用者を users に作らず、registration_invitations にアドレスと最終送信日時（sent_at）を保持する。再送は1分以上空くため、送信日時で各回を区別できる。署名付きリンクに発行時の sent_at を含め、招待の現在値と照合する。再送が失敗すると日時の更新もロールバックされ、直前のリンクを使える。登録成功時には同じトランザクションで招待の user_id に新しい利用者を記録する。登録リンクは user_id が空の招待だけに使える。初回発行・最終送信・登録の日時は、招待の created_at と sent_at、利用者の created_at から確認する。

## 確認メールの申請結果（2026年12月16日、[LET-63](https://linear.app/lettuce222/issue/LET-63)）

`RegistrationInvitation.deliver_to` は招待オブジェクトを返し、コントローラーは `errors` で応答を決める。エラーがなければ、登録済みや再送間隔内で送信を省いた場合も同じ確認画面へ進む。メールアドレスが不正な場合は 422 で入力画面を再表示する。

確認メールの送信時にタイムアウトなどが発生した場合は、招待の作成や送信日時の更新をロールバックし、`:base` に `:delivery_failed` を追加する。入力済みのアドレスを残し、503 で再試行を案内する。送信処理に限って例外を捕捉し、招待を保存する際の例外は入力エラーや送信失敗に変換しない。

## 参考資料

[Brevoの送信者要件](https://help.brevo.com/hc/en-us/articles/14925263522578-Comply-with-Gmail-Yahoo-and-Microsoft-s-requirements-for-email-senders)・[Resendのドメイン認証](https://resend.com/docs/dashboard/domains/introduction)
