require "rails_helper"

RSpec.describe DatabaseHealthCheck do
  describe ".healthy?" do
    it "DBに問い合わせて応答があれば正常と判定する" do
      expect(ActiveRecord::Base.connection).to receive(:select_value).with("SELECT 1").and_call_original

      expect(described_class.healthy?).to be(true)
    end

    it "接続を取得できなければ異常と判定する" do
      allow(ActiveRecord::Base).to receive(:with_connection).and_raise(ActiveRecord::ConnectionNotEstablished)

      expect(described_class.healthy?).to be(false)
    end

    it "クエリの実行に失敗した場合も異常と判定する" do
      allow(ActiveRecord::Base.connection).to receive(:select_value).and_raise(ActiveRecord::StatementInvalid)

      expect(described_class.healthy?).to be(false)
    end
  end
end
