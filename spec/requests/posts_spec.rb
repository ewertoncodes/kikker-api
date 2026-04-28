require 'rails_helper'

RSpec.describe "Posts", type: :request do
  describe "POST /api/posts" do
    context "with valid parameters" do
      let(:user) { User.create!(login: "test_user") }
      let(:valid_attributes) do
        {
          login: user.login,
          title: Faker::Lorem.sentence,
          body: Faker::Lorem.paragraph,
          ip: Faker::Internet.ip_v4_address
        }
      end

      it "creates a new Post" do
        expect {
          post "/api/posts", params: { post: valid_attributes }
        }.to change(Post, :count).by(1)
      end
    end
  end

  describe "GET /api/posts/top" do
    context "when there are posts with ratings" do
      before do
        10.times do |i|
          post = create(:post, title: "Post #{i + 1}")
          create(:rating, post: post, value: rand(1..5))
        end
      end

      it "returns the top 5 posts" do
        get "/api/posts/top"
        expect(response).to have_http_status(:success)
        expect(JSON.parse(response.body).size).to eq(10)
      end
    end
  end

  describe "GET /api/posts/ips_by_authors" do
    context "when there are posts from different authors" do
      it "returns IPs with their authors" do
        user1 = create(:user, login: "john")
        user2 = create(:user, login: "jane")
        
        create(:post, user: user1, ip: "192.168.1.1")
        create(:post, user: user2, ip: "192.168.1.1")

        get "/api/posts/ips_by_authors"

        expect(response).to have_http_status(:success)
        json = JSON.parse(response.body)
        expect(json.first["ip"]).to eq("192.168.1.1")
        expect(json.first["authors"]).to contain_exactly("jane", "john")
      end
    end
  end
end
