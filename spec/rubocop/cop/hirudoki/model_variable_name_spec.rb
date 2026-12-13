require "rubocop"
require "rubocop/rspec/support"
require_relative "../../../../lib/rubocop/cop/hirudoki/model_variable_name"

RSpec.describe RuboCop::Cop::Hirudoki::ModelVariableName, :config do
  it "アクション内のインスタンス変数とローカル変数の省略を検出する" do
    expect_offense(<<~RUBY)
      def index
        @menus = DailyMenu.on_sale
        ^^^^^^ Use @daily_menus.
        area = DeliveryArea.first
        ^^^^ Use delivery_area.
        other_menu = DailyMenu.last
        ^^^^^^^^^^ Use other_daily_menu.
        @ordered_by_menu = Order.group(:daily_menu_id).sum(:quantity)
        ^^^^^^^^^^^^^^^^ Use @ordered_by_daily_menu.
      end
    RUBY
  end

  it "引数とブロック変数の省略を検出する" do
    expect_offense(<<~RUBY)
      def generate(order_setting, invitation:)
                   ^^^^^^^^^^^^^ Use recurring_order_setting.
                                  ^^^^^^^^^^ Use registration_invitation.
        delivery_areas.each do |area|
                                ^^^^ Use delivery_area.
        end
      end
    RUBY
  end

  it "ビューで参照するインスタンス変数の省略を検出する" do
    expect_offense(<<~RUBY, "app/views/daily_menus/index.html.erb")
      @areas.map(&:name)
      ^^^^^^ Use @delivery_areas.
    RUBY
  end

  it "多重代入やパターンマッチで定義するローカル変数も検出する" do
    expect_offense(<<~RUBY)
      menu, area = pair
      ^^^^ Use daily_menu.
            ^^^^ Use delivery_area.
      case result
      in [order, setting]
                 ^^^^^^^ Use recurring_order_setting.
        order
      end
    RUBY
  end

  it "スペックのletや名前付きsubjectの省略を検出する" do
    expect_offense(<<~RUBY)
      let(:menu) { create(:daily_menu) }
          ^^^^^ Use daily_menu.
      let!(:settings) { create_list(:recurring_order_setting, 2) }
           ^^^^^^^^^ Use recurring_order_settings.
      subject(:generation) { described_class.new }
              ^^^^^^^^^^^ Use recurring_order_generation.
    RUBY
  end

  it "正式名を含む変数、別の単語、メソッド呼び出し、文字列やハッシュのキーを許可する" do
    expect_no_offenses(<<~RUBY)
      @daily_menus = DailyMenu.on_sale
      @ordered_by_daily_menu = {}
      selected_delivery_area = delivery_areas.first
      recurring_order_settings.each { |recurring_order_setting| save(recurring_order_setting) }
      menuitem = { menu: "@area" }
      form.text_area :comment
      let(:registration_invitation) { RegistrationInvitation.new }
      subject(:recurring_order_generation) { described_class.new }
    RUBY
  end
end
