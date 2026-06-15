# frozen_string_literal: true

module AuthHelpers
  def auth_headers(user)
    token = JWT.encode(
      { sub: user.id, org_id: user.organization_id, exp: 15.minutes.from_now.to_i, type: "access" },
      JwtService::SECRET,
      "HS256"
    )
    { "Authorization" => "Bearer #{token}" }
  end

  def json
    JSON.parse(response.body)
  end
end

RSpec.configure do |config|
  config.include AuthHelpers, type: :request
end
