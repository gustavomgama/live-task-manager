# frozen_string_literal: true

class ApplicationService
  Result = Struct.new(:success?, :data, :error, keyword_init: true)

  private

  def success(data = {})
    Result.new(success?: true, data:)
  end

  def failure(error)
    Result.new(success?: false, error:)
  end

  # ponytail: shared by Register/Login/Refresh services — one home for token issuance
  def issue_tokens(user, parent_digest: nil)
    jwt = JwtService.new
    access = jwt.encode_access_token(user)
    refresh = jwt.encode_refresh_token

    user.refresh_tokens.create!(
      token_digest: refresh.data[:digest],
      expires_at: refresh.data[:expires_at],
      parent_digest:
    )

    { access_token: access.data[:token], refresh_token: refresh.data[:raw] }
  end
end
