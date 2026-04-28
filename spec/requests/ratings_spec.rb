# spec/requests/ratings_spec.rb
require 'rails_helper'

RSpec.describe "Ratings", type: :request do
  describe "POST /api/posts/:post_id/ratings" do
    let(:user) { create(:user) }
    let(:post_record) { create(:post) }

    context "with valid parameters" do
      let(:valid_attributes) { { rating: { value: 5, user_id: user.id } } }

      it "creates a new Rating" do
        expect {
          post "/api/posts/#{post_record.id}/ratings", params: valid_attributes, as: :json
        }.to change(Rating, :count).by(1)
      end

      it "returns rating and average rating" do
        post "/api/posts/#{post_record.id}/ratings", params: valid_attributes, as: :json

        expect(response).to have_http_status(:created)
        json = JSON.parse(response.body)
        expect(json["rating"]["value"]).to eq(5)
        expect(json["average_rating"].to_f).to eq(5.0)
      end
    end

    context "when user already rated the post" do
      before do
        create(:rating, post: post_record, user: user, value: 3)
      end

      it "does not allow duplicate rating" do
        expect {
          post "/api/posts/#{post_record.id}/ratings", 
               params: { rating: { value: 5, user_id: user.id } }, 
               as: :json
        }.not_to change(Rating, :count)

        expect(response).to have_http_status(:unprocessable_entity)
      end
    end
  end
end
