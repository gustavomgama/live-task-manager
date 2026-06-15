# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Api::V1::Profiles", type: :request do
  let(:user) { create(:user) }
  let(:headers) { auth_headers(user) }

  before do
    Current.organization = user.organization
    Current.user = user
  end

  after { Current.reset }

  describe "GET /api/v1/profile" do
    it "returns the current user" do
      get "/api/v1/profile", headers: headers
      expect(response).to have_http_status(:ok)
      expect(json["data"]["attributes"]["name"]).to eq(user.name)
      expect(json["data"]["attributes"]["email"]).to eq(user.email)
    end

    it "includes the organization" do
      get "/api/v1/profile", headers: headers
      expect(json["included"]).to be_present
      org = json["included"].find { |i| i["type"] == "organization" }
      expect(org["attributes"]["name"]).to eq(user.organization.name)
    end

    it "returns 401 without auth" do
      get "/api/v1/profile"
      expect(response).to have_http_status(:unauthorized)
    end
  end

  describe "PATCH /api/v1/profile" do
    it "updates the user's name" do
      patch "/api/v1/profile", params: { name: "New Name" }, headers: headers, as: :json
      expect(response).to have_http_status(:ok)
      expect(user.reload.name).to eq("New Name")
    end

    it "updates the user's email" do
      patch "/api/v1/profile", params: { email: "new@example.com" }, headers: headers, as: :json
      expect(response).to have_http_status(:ok)
      expect(user.reload.email).to eq("new@example.com")
    end
  end

  describe "PUT /api/v1/profile/password" do
    it "updates the password with correct current password" do
      put "/api/v1/profile/password",
          params: { current_password: "Password1!", new_password: "NewPass1!", new_password_confirmation: "NewPass1!" },
          headers: headers,
          as: :json
      expect(response).to have_http_status(:ok)
      expect(user.reload.authenticate("NewPass1!")).to be_truthy
    end

    it "returns 401 with incorrect current password" do
      put "/api/v1/profile/password",
          params: { current_password: "wrong", new_password: "NewPass1!", new_password_confirmation: "NewPass1!" },
          headers: headers,
          as: :json
      expect(response).to have_http_status(:unauthorized)
    end
  end
end
