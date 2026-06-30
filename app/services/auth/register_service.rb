# frozen_string_literal: true

module Auth
  class RegisterService < ApplicationService
    def call(org_name:, name:, email:, password:)
      organization = Organization.create!(name: org_name, slug: org_name.parameterize)
      user = organization.users.create!(name:, email:, password:, password_confirmation: password)

      jwt = JwtService.new
      access = jwt.encode_access_token(user)
      refresh = jwt.encode_refresh_token

      user.refresh_tokens.create!(
        token_digest: refresh.data[:digest],
        expires_at: refresh.data[:expires_at]
      )

      success(
        user:,
        organization:,
        access_token: access.data[:token],
        refresh_token: refresh.data[:raw]
      )
    rescue ActiveRecord::RecordInvalid => e
      failure(e.record.errors.full_messages.join(", "))
    end
  end
end
