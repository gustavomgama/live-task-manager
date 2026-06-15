# frozen_string_literal: true

require "rails_helper"

RSpec.describe ApplicationCable::Connection, type: :channel do
  let(:user) { create(:user) }

  it "connects with a valid JWT" do
    result = JwtService.new.encode_access_token(user)
    connect "/cable", params: { token: result.data[:token] }
    expect(connection.current_user).to eq(user)
  end

  it "rejects connection with an invalid JWT" do
    expect { connect "/cable", params: { token: "bogus" } }
      .to have_rejected_connection
  end

  it "rejects connection with a JWT for a deleted user" do
    token = JWT.encode(
      { sub: 9_999_999, org_id: 1, exp: 15.minutes.from_now.to_i, type: "access" },
      JwtService::SECRET,
      "HS256"
    )
    expect { connect "/cable", params: { token: } }
      .to have_rejected_connection
  end
end
