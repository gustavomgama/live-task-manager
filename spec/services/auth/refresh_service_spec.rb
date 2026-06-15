# frozen_string_literal: true

require "rails_helper"

RSpec.describe Auth::RefreshService do
  subject(:service) { described_class.new }

  let!(:user) { create(:user) }
  let!(:refresh_token) do
    create(:refresh_token, user: user)
  end

  let(:raw_token) do
    # Build the raw token that would produce the stored digest
    token_raw = SecureRandom.urlsafe_base64(32)
    refresh_token.update!(token_digest: Digest::SHA256.hexdigest(token_raw))
    token_raw
  end

  before do
    Current.organization = user.organization
    Current.user = user
  end

  after { Current.reset }

  describe "#call" do
    it "returns a new token pair" do
      result = service.call(refresh_token_raw: raw_token)
      expect(result.success?).to be(true)
      expect(result.data[:access_token]).to be_a(String)
      expect(result.data[:refresh_token]).to be_a(String)
    end

    it "revokes the old refresh token" do
      service.call(refresh_token_raw: raw_token)
      expect(refresh_token.reload.revoked_at).to be_present
    end

    it "creates a new refresh token" do
      expect { service.call(refresh_token_raw: raw_token) }
        .to change(user.refresh_tokens, :count).by(1)
    end

    it "sets the parent digest on the new token" do
      _ = raw_token
      old_digest = refresh_token.reload.token_digest
      result = service.call(refresh_token_raw: raw_token)
      new_token = user.refresh_tokens.active.last
      expect(new_token.parent_digest).to eq(old_digest)
    end

    context "with invalid token" do
      it "fails with a bogus token" do
        result = service.call(refresh_token_raw: "bogus")
        expect(result.success?).to be(false)
      end

      it "fails with an expired token" do
        refresh_token.update!(expires_at: 1.minute.ago)
        result = service.call(refresh_token_raw: raw_token)
        expect(result.success?).to be(false)
      end

      it "fails with a revoked token" do
        refresh_token.update!(revoked_at: Time.current)
        result = service.call(refresh_token_raw: raw_token)
        expect(result.success?).to be(false)
      end
    end
  end
end
