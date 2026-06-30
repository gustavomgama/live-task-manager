# frozen_string_literal: true

class JwtService < ApplicationService
  SECRET = ENV.fetch("JWT_SECRET", "dev_secret_changeme")
  ACCESS_TTL = 15.minutes
  REFRESH_TTL = 7.days

  def encode_access_token(user)
    payload = {
      sub: user.id,
      org_id: user.organization.id,
      exp: ACCESS_TTL.from_now.to_i,
      type: "access"
    }
    token = JWT.encode(payload, SECRET, "HS256")
    success(token:)
  end

  def encode_refresh_token
    raw = SecureRandom.urlsafe_base64(32)
    digest = Digest::SHA256.hexdigest(raw)
    expires_at = REFRESH_TTL.from_now
    success(raw:, digest:, expires_at:)
  end

  def decode(token)
    decoded = JWT.decode(token, SECRET, true, algorithm: "HS256")
    success(decoded.first.symbolize_keys)
  rescue JWT::DecodeError, JWT::ExpiredSignature => e
    failure(e.message)
  end
end
