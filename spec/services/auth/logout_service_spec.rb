# frozen_string_literal: true

require "rails_helper"

RSpec.describe Auth::LogoutService do
  subject(:service) { described_class.new }

  let!(:user) { create(:user) }
  let!(:refresh_token) { create(:refresh_token, user: user) }
  let(:raw_token) do
    token_raw = SecureRandom.urlsafe_base64(32)
    refresh_token.update!(token_digest: Digest::SHA256.hexdigest(token_raw))
    token_raw
  end

  describe "#call" do
    it "revokes the refresh token" do
      service.call(refresh_token_raw: raw_token)
      expect(refresh_token.reload.revoked_at).to be_present
    end

    it "returns success" do
      result = service.call(refresh_token_raw: raw_token)
      expect(result.success?).to be(true)
    end

    it "succeeds even with a bogus token" do
      result = service.call(refresh_token_raw: "bogus")
      expect(result.success?).to be(true)
    end
  end
end
