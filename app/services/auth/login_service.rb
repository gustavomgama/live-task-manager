# frozen_string_literal: true

module Auth
  class LoginService < ApplicationService
    def call(email:, password:)
      user = User.unscoped.find_by(email:)
      return failure("Invalid email or password") unless user&.authenticate(password)

      tokens = issue_tokens(user)
      success(user:, organization: user.organization, **tokens)
    end
  end
end
