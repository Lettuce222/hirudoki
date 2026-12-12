require "rails_helper"

RSpec.describe HealthController, type: :request do
  it "DBが正常ならRails標準のヘルスチェック画面を返す" do
    expect(rails_health_check_path).to eq("/up")

    get rails_health_check_path

    expect(response).to have_http_status(:ok)
    expect(response.media_type).to eq("text/html")
    expect(response.body).to include("background-color: green")
  end

  it "JSONでのリクエストには稼働状態を返す" do
    get rails_health_check_path, as: :json

    expect(response).to have_http_status(:ok)
    expect(response.parsed_body).to include("status" => "up")
  end

  it "DBが異常なら詳細を含めず503を返す" do
    allow(DatabaseHealthCheck).to receive(:healthy?).and_return(false)

    get rails_health_check_path

    expect(response).to have_http_status(:service_unavailable)
    expect(response.media_type).to eq("text/plain")
    expect(response.body).to eq("Service unavailable")
  end
end
