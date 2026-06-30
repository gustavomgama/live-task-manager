# frozen_string_literal: true

module Auth
  class LoginService < ApplicationService
    def call(email:, password:)
      user = User.unscoped.find_by(email:)
      return failure("Invalid email or password") unless user&.authenticate(password)

      jwt = JwtService.new
      access = jwt.encode_access_token(user)
      refresh = jwt.encode_refresh_token

      user.refresh_tokens.create!(
        token_digest: refresh.data[:digest],
        expires_at: refresh.data[:expires_at]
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
