require 'rails_helper'

RSpec.describe "Ratings", type: :request do
  describe "POST /api/posts/:post_id/ratings" do
    context "with valid parameters" do
      let!(:user) { User.create!(login: "rater_user") }
      let!(:post_record) { Post.create!(title: "Test Post", body: "Test Body", ip: "127.0.0.1", user: User.create!(login: "post_author")) }
      let(:valid_attributes) { { rating: { value: 5, user_id: user.id } } }

      it "creates a new Rating" do
        expect {
          post "/api/posts/#{post_record.id}/ratings", params: valid_attributes, as: :json
        }.to change(Rating, :count).by(1)
      end

      it "renders a JSON response with the new rating" do
        post "/api/posts/#{post_record.id}/ratings", params: valid_attributes, as: :json
        expect(response).to have_http_status(:created)
        expect(response.content_type).to match(a_string_including("application/json"))
      end
    end
  end
end
