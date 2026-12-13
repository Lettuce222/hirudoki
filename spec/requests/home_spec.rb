require "rails_helper"

RSpec.describe HomeController, type: :request do
  describe "GET /" do
    it "公開ページもHTTPとTurboのキャッシュに保存させない" do
      get root_path

      expect(response.headers.fetch("Cache-Control").split(/,\s*/)).to include("no-store")
      expect(response.parsed_body.at_css('meta[name="turbo-cache-control"][content="no-cache"]')).to be_present
    end

    it "renders the application name" do
      get root_path

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("ひるどき")
    end
  end
end
