require "rails_helper"

RSpec.describe HealthController, type: :request do
  it "DBが正常なら /up で200を返す" do
    expect(rails_health_check_path).to eq("/up")

    get rails_health_check_path

    expect(response).to have_http_status(:ok)
  end

  it "JSONでのリクエストには稼働状態を返す" do
    get rails_health_check_path, as: :json

    aggregate_failures do
      expect(response).to have_http_status(:ok)
      expect(response.parsed_body).to include("status" => "up")
    end
  end

  it "DBが異常なら503を返す" do
    allow(DatabaseHealthCheck).to receive(:healthy?).and_return(false)

    get rails_health_check_path

    expect(response).to have_http_status(:service_unavailable)
  end
end
