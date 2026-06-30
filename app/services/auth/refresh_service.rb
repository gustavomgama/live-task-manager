# frozen_string_literal: true

module Auth
  class RefreshService < ApplicationService
    def call(refresh_token_raw:)
      digest = Digest::SHA256.hexdigest(refresh_token_raw)
      stored = RefreshToken.active.find_by(token_digest: digest)
      return failure("Invalid and/or expired refresh token") unless stored

      stored.update!(revoked_at: Time.current)

      user = User.unscoped.find(stored.user_id)
      jwt = JwtService.new
      access = jwt.encode_access_token(user)
      refresh = jwt.encode_refresh_token

      user.refresh_tokens.create!(
        token_digest: refresh.data[:digest],
        expires_at: refresh.data[:expires_at],
        parent_digest: digest
      )

      Current.organization = user.organization
      Current.user = user

      success(
        user:,
        organization: user.organization,
        access_token: access.data[:token],
        refresh_token: refresh.data[:raw]
      )
    end
  end
end
