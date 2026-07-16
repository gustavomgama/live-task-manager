# frozen_string_literal: true

module Auth
  class RefreshService < ApplicationService
    def call(refresh_token_raw:)
      digest = Digest::SHA256.hexdigest(refresh_token_raw)
      stored = RefreshToken.active.find_by(token_digest: digest)
      return failure("Invalid and/or expired refresh token") unless stored

      stored.update!(revoked_at: Time.current)
      user = User.unscoped.find(stored.user_id)
      tokens = issue_tokens(user, parent_digest: digest)

      success(user:, organization: user.organization, **tokens)
    end
  end
end
