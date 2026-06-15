# frozen_string_literal: true

require "rails_helper"

RSpec.describe RefreshToken, type: :model do
  subject(:refresh_token) { build(:refresh_token) }

  describe "associations" do
    it { is_expected.to belong_to(:user) }
  end

  describe "validations" do
    it { is_expected.to validate_presence_of(:token_digest) }
    it { is_expected.to validate_presence_of(:expires_at) }
  end

  describe "scopes" do
    describe ".active" do
      it "includes non-revoked, non-expired tokens" do
        token = create(:refresh_token)
        expect(described_class.active).to include(token)
      end

      it "excludes revoked tokens" do
        token = create(:refresh_token, revoked_at: Time.current)
        expect(described_class.active).not_to include(token)
      end

      it "excludes expired tokens" do
        token = create(:refresh_token, expires_at: 1.minute.ago)
        expect(described_class.active).not_to include(token)
      end
    end
  end

  describe "factory" do
    it { is_expected.to be_valid }
  end
end
