require 'rails_helper'

RSpec.describe LocationsController, type: :controller do
  describe "GET #search" do
    it "renders the search form" do
      get :search
      expect(response).to have_http_status(:success)
      expect(response).to render_template(:index)
    end
  end

  describe "POST #result" do
    context "valid zipcode" do
      let(:zipcode) { "507002" }

      before do
        allow(WeatherService).to receive(:fetch_weather)
          .with(zipcode, "IN")
          .and_return({
            location: "Nizamabad",
            zipcode: zipcode,
            temperature: 30,
            temp_max: 32,
            temp_min: 28,
            description: "Clear sky",
            fetched_at: Time.now,
            fromCache: false
          })
      end

      it "assigns @weather and renders result" do
        post :result, params: { zipcode: zipcode }
        expect(assigns(:weather)).not_to be_nil
        expect(response).to render_template(:result)
      end
    end
  end
end