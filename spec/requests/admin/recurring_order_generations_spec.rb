require "rails_helper"

RSpec.describe Admin::RecurringOrderGenerationsController, type: :request do
  include Devise::Test::IntegrationHelpers

  let(:served_on) { Date.new(2028, 2, 29) }

  context "利用者としてログイン済みの場合" do
    before { sign_in create(:user) }

    it "管理者用の生成操作を実行できない" do
      post admin_recurring_order_generations_path, params: { recurring_order_generation: { served_on: } }

      expect(response).to redirect_to(new_administrator_session_path)
    end
  end

  context "管理者としてログイン済みの場合" do
    before { sign_in create(:administrator) }

    context "提供日に和食の献立だけがある場合" do
      around { |example| travel_to(Time.zone.local(2028, 2, 28, 9), &example) }

      before do
        create(:daily_menu, served_on:)
        create(:recurring_order_setting, user: create(:user, name: "太郎"), bento_type: "和食")
        create(:recurring_order_setting, user: create(:user, name: "花子"), bento_type: "洋食")
      end

      it "生成件数とスキップ件数、献立がない利用者の名前と理由を表示する" do
        post admin_recurring_order_generations_path, params: { recurring_order_generation: { served_on: } }

        document = Capybara.string(response.body)
        aggregate_failures "初回の生成結果" do
          expect(response).to have_http_status(:ok)
          expect(document).to have_css("[role='status']", text: "生成 1件・スキップ 1件")
          expect(document).to have_table("スキップした定期注文", with_rows: [ [ "花子", "販売中の献立がありません。" ] ])
        end
      end

      it "同じ提供日で再生成すると、生成済みの利用者とスキップ理由を表示する" do
        post admin_recurring_order_generations_path, params: { recurring_order_generation: { served_on: } }
        expect(response.body).to include("生成 1件・スキップ 1件")

        post admin_recurring_order_generations_path, params: { recurring_order_generation: { served_on: } }

        document = Capybara.string(response.body)
        aggregate_failures "再生成の結果" do
          expect(response).to have_http_status(:ok)
          expect(document).to have_css("[role='status']", text: "生成 0件・スキップ 2件")
          expect(document).to have_table("スキップした定期注文", with_rows: [ [ "太郎", "この対象日は生成済みです。" ] ])
        end
      end
    end

    it "対象日の初期値を当日締切後は翌日にする" do
      travel_to(Time.zone.local(2028, 2, 28, 10)) do
        get new_admin_recurring_order_generation_path
      end

      aggregate_failures do
        expect(response).to have_http_status(:ok)
        expect(Nokogiri::HTML(response.body).at_css("input[type=date]")["value"]).to eq(served_on.iso8601)
      end
    end

    it "受付期間外の対象日にはエラーを表示する" do
      travel_to(Time.zone.local(2028, 2, 28, 9)) do
        post admin_recurring_order_generations_path, params: { recurring_order_generation: { served_on: served_on + 14 } }
      end

      aggregate_failures do
        expect(response).to have_http_status(:unprocessable_content)
        expect(response.body).to include("提供日は注文受付期間内の日付を指定してください。")
      end
    end

    it "対象日が土日なら生成もスキップも0件と表示する" do
      travel_to(Time.zone.local(2028, 2, 28, 9)) do
        post admin_recurring_order_generations_path, params: { recurring_order_generation: { served_on: served_on + 4 } }
      end

      aggregate_failures do
        expect(response).to have_http_status(:ok)
        expect(response.body).to include("生成 0件・スキップ 0件")
      end
    end
  end
end
