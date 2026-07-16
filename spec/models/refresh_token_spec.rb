# frozen_string_literal: true

require "rails_helper"

# == Schema Information
#
# Table name: refresh_tokens
#
#  id            :bigint           not null, primary key
#  expires_at    :datetime         not null
#  parent_digest :string
#  revoked_at    :datetime
#  token_digest  :string           not null
#  created_at    :datetime         not null
#  updated_at    :datetime         not null
#  user_id       :bigint           not null
#
# Indexes
#
#  index_refresh_tokens_on_expires_at    (expires_at)
#  index_refresh_tokens_on_token_digest  (token_digest) UNIQUE
#  index_refresh_tokens_on_user_id       (user_id)
#
# Foreign Keys
#
#  fk_rails_...  (user_id => users.id)
#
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
