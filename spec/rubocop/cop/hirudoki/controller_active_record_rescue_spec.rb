require "rubocop"
require "rubocop/rspec/support"
require_relative "../../../../lib/rubocop/cop/hirudoki/controller_active_record_rescue"

RSpec.describe RuboCop::Cop::Hirudoki::ControllerActiveRecordRescue, :config do
  it "アクション内でActive Recordの例外を捕捉した行を指摘する" do
    expect_offense(<<~RUBY)
      def show
        check_database
      rescue ActiveRecord::ActiveRecordError => error
             ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ Handle Active Record errors in the model.
        report(error)
      end
    RUBY
  end

  it "複数の例外を指定した場合も対象の例外だけを指摘する" do
    expect_offense(<<~RUBY)
      begin
        save
      rescue Date::Error, ::ActiveRecord::RecordNotUnique, ActiveRecord::InvalidForeignKey
                          ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ Handle Active Record errors in the model.
                                                           ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ Handle Active Record errors in the model.
        retry
      end
    RUBY
  end

  it "rescue_fromの定数指定と文字列指定を検出する" do
    expect_offense(<<~RUBY)
      rescue_from ActiveRecord::RecordInvalid, with: :invalid
                  ^^^^^^^^^^^^^^^^^^^^^^^^^^^ Handle Active Record errors in the model.
      self.rescue_from "::ActiveRecord::StatementInvalid" do
                       ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ Handle Active Record errors in the model.
      end
    RUBY
  end

  it "既存の行を一時許可しても同じメソッドに追加した例外は指摘する" do
    expect_offense(<<~RUBY)
      def create
        save
      rescue ActiveRecord::RecordInvalid # rubocop:todo Hirudoki/ControllerActiveRecordRescue
        render :new
      rescue ActiveRecord::RecordNotUnique
             ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ Handle Active Record errors in the model.
        render :new
      end
    RUBY
  end

  it "RecordNotFoundもrescue_fromとrescueの両方で指摘する" do
    expect_offense(<<~RUBY)
      rescue_from ActiveRecord::RecordNotFound, with: :not_found
                  ^^^^^^^^^^^^^^^^^^^^^^^^^^^^ Handle Active Record errors in the model.

      def show
        find_record
      rescue ActiveRecord::RecordNotFound
             ^^^^^^^^^^^^^^^^^^^^^^^^^^^^ Handle Active Record errors in the model.
        head :not_found
      end
    RUBY
  end

  it "他の名前空間の例外や型を指定しないrescueは指摘しない" do
    expect_no_offenses(<<~RUBY)
      rescue_from Date::Error, with: :invalid
      rescue_from "Other::ActiveRecord::RecordInvalid", with: :invalid

      def show
        find_record
      rescue
        raise
      end
    RUBY
  end
end
