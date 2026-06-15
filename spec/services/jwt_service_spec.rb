# frozen_string_literal: true

require "rails_helper"

RSpec.describe JwtService do
  subject(:service) { described_class.new }

  let(:user) { create(:user) }

  describe "#encode_access_token" do
    it "returns a successful result with a token" do
      result = service.encode_access_token(user)
      expect(result.success?).to be(true)
      expect(result.data[:token]).to be_a(String)
    end
  end

  describe "#encode_refresh_token" do
    it "returns a successful result with raw, digest, and expires_at" do
      result = service.encode_refresh_token
      expect(result.success?).to be(true)
      expect(result.data[:raw]).to be_a(String)
      expect(result.data[:digest]).to be_a(String)
      expect(result.data[:expires_at]).to be > Time.current
    end
  end

  describe "#decode" do
    it "decodes a valid access token" do
      token = service.encode_access_token(user).data[:token]
      result = service.decode(token)
      expect(result.success?).to be(true)
      expect(result.data[:sub]).to eq(user.id)
      expect(result.data[:org_id]).to eq(user.organization_id)
      expect(result.data[:type]).to eq("access")
    end

    it "fails for an expired token" do
      payload = { sub: user.id, exp: 1.minute.ago.to_i, type: "access" }
      expired = JWT.encode(payload, JwtService::SECRET, "HS256")
      result = service.decode(expired)
      expect(result.success?).to be(false)
    end

    it "fails for a tampered token" do
      token = service.encode_access_token(user).data[:token]
      tampered = token + "x"
      result = service.decode(tampered)
      expect(result.success?).to be(false)
    end

    it "fails for a token with wrong secret" do
      payload = { sub: user.id, exp: 15.minutes.from_now.to_i, type: "access" }
      wrong = JWT.encode(payload, "wrong_secret", "HS256")
      result = service.decode(wrong)
      expect(result.success?).to be(false)
    end
  end
end
