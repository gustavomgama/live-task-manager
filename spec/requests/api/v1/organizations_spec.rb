# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Api::V1::Organizations", type: :request do
  let(:user) { create(:user) }
  let(:headers) { auth_headers(user) }

  before do
    Current.organization = user.organization
    Current.user = user
  end

  after { Current.reset }

  describe "GET /api/v1/organization" do
    it "returns the organization" do
      get "/api/v1/organization", headers: headers
      expect(response).to have_http_status(:ok)
      expect(json["data"]["attributes"]["name"]).to eq(user.organization.name)
    end
  end

  describe "PATCH /api/v1/organization" do
    it "updates the organization name" do
      patch "/api/v1/organization", params: { name: "New Org Name" }, headers: headers, as: :json
      expect(response).to have_http_status(:ok)
      expect(user.organization.reload.name).to eq("New Org Name")
    end
  end

  describe "GET /api/v1/organization/members" do
    it "returns the organization members" do
      create(:user, organization: user.organization)
      get "/api/v1/organization/members", headers: headers
      expect(response).to have_http_status(:ok)
      expect(json["data"].size).to eq(2)
    end

    it "does not include members from other orgs" do
      create(:user)
      get "/api/v1/organization/members", headers: headers
      expect(json["data"].size).to eq(1)
    end
  end
end
