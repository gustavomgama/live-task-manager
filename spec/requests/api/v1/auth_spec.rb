# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Api::V1::Auth", type: :request do
  describe "POST /api/v1/auth/register" do
    let(:valid_params) do
      { org_name: "MyOrg", name: "Alice", email: "alice@example.com", password: "Password1!" }
    end

    it "creates a new organization and user" do
      expect { post "/api/v1/auth/register", params: valid_params, as: :json }
        .to change(Organization, :count).by(1)
        .and change(User.unscoped, :count).by(1)
    end

    it "returns 201 and tokens" do
      post "/api/v1/auth/register", params: valid_params, as: :json
      expect(response).to have_http_status(:created)
      body = json
      expect(body).to include("access_token", "refresh_token", "user", "organization")
    end

    it "returns 422 with invalid params" do
      post "/api/v1/auth/register", params: { org_name: "", name: "", email: "", password: "" }, as: :json
      expect(response).to have_http_status(:unprocessable_content)
    end
  end

  describe "POST /api/v1/auth/login" do
    let!(:user) { create(:user, password: "Password1!") }

    it "returns 200 with tokens" do
      post "/api/v1/auth/login", params: { email: user.email, password: "Password1!" }, as: :json
      expect(response).to have_http_status(:ok)
      body = json
      expect(body).to include("access_token", "refresh_token", "user", "organization")
    end

    it "returns 401 with wrong password" do
      post "/api/v1/auth/login", params: { email: user.email, password: "wrong" }, as: :json
      expect(response).to have_http_status(:unauthorized)
    end
  end

  describe "POST /api/v1/auth/refresh" do
    let!(:user) { create(:user) }
    let!(:refresh_token) { create(:refresh_token, user: user) }
    let(:raw_token) do
      token_raw = SecureRandom.urlsafe_base64(32)
      refresh_token.update!(token_digest: Digest::SHA256.hexdigest(token_raw))
      token_raw
    end

    it "returns 200 with a new token pair" do
      post "/api/v1/auth/refresh", params: { refresh_token: raw_token }, as: :json
      expect(response).to have_http_status(:ok)
      body = json
      expect(body).to include("access_token", "refresh_token")
    end

    it "returns 401 with an invalid token" do
      post "/api/v1/auth/refresh", params: { refresh_token: "bogus" }, as: :json
      expect(response).to have_http_status(:unauthorized)
    end
  end

  describe "DELETE /api/v1/auth/logout" do
    let!(:user) { create(:user) }
    let!(:refresh_token) { create(:refresh_token, user: user) }
    let(:raw_token) do
      token_raw = SecureRandom.urlsafe_base64(32)
      refresh_token.update!(token_digest: Digest::SHA256.hexdigest(token_raw))
      token_raw
    end

    it "returns 200" do
      delete "/api/v1/auth/logout", params: { refresh_token: raw_token }, as: :json
      expect(response).to have_http_status(:ok)
    end

    it "revokes the token" do
      expect { delete "/api/v1/auth/logout", params: { refresh_token: raw_token }, as: :json }
        .to change { refresh_token.reload.revoked_at }.from(nil)
    end
  end
end
