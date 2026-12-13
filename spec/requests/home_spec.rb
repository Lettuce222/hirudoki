require "rails_helper"

RSpec.describe HomeController, type: :request do
  describe "GET /" do
    it "renders the application name" do
      get root_path

      aggregate_failures do
        expect(response).to have_http_status(:ok)
        expect(response.body).to include("ひるどき")
      end
    end
  end
end
