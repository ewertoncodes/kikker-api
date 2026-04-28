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
end
