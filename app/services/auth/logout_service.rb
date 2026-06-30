# frozen_string_literal: true

module Auth
  class LogoutService < ApplicationService
    def call(refresh_token_raw:)
      digest = Digest::SHA256.hexdigest(refresh_token_raw)
      stored = RefreshToken.find_by(token_digest: digest)
      return success unless stored

      stored.update!(revoked_at: Time.current)
      success
    end
  end
end
