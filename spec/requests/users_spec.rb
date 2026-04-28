require 'rails_helper'

RSpec.describe "Users", type: :request do
  describe "POST /users" do
    let(:valid_attributes) { { user: { login: "test_user" } } }
    let(:invalid_attributes) { { user: { login: "" } } }

    context "with valid parameters" do
      it "creates a new User" do
        expect {
          post api_users_url, params: valid_attributes, as: :json
        }.to change(User, :count).by(1)
      end

      it "renders a JSON response with the new user" do
        post api_users_url, params: valid_attributes, as: :json
        expect(response).to have_http_status(:created)
        expect(response.content_type).to match(a_string_including("application/json"))

        json_response = JSON.parse(response.body)
        expect(json_response["login"]).to eq("test_user")
      end
    end

    context "with a duplicate login" do
      before do
        User.create!(login: "test_user")
      end

      it "does not create a new User" do
        expect {
          post api_users_url, params: valid_attributes, as: :json
        }.to change(User, :count).by(0)
      end

      it "renders a JSON response with errors for the new user" do
        post api_users_url, params: valid_attributes, as: :json
        expect(response).to have_http_status(:unprocessable_entity)
        expect(response.content_type).to match(a_string_including("application/json"))

        json_response = JSON.parse(response.body)
        expect(json_response["errors"]).to include("Login has already been taken")
      end
    end

    context "with invalid parameters" do
      it "does not create a new User" do
        expect {
          post api_users_url, params: invalid_attributes, as: :json
        }.to change(User, :count).by(0)
      end

      it "renders a JSON response with errors for the new user" do
        post api_users_url, params: invalid_attributes, as: :json
        expect(response).to have_http_status(:unprocessable_entity)
        expect(response.content_type).to match(a_string_including("application/json"))
      end
    end
  end
end
