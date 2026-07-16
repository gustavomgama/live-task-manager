# frozen_string_literal: true

module Auth
  class RegisterService < ApplicationService
    def call(org_name:, name:, email:, password:)
      organization = Organization.create!(name: org_name, slug: org_name.parameterize)
      user = organization.users.create!(name:, email:, password:, password_confirmation: password)
      tokens = issue_tokens(user)

      success(user:, organization:, **tokens)
    rescue ActiveRecord::RecordInvalid => e
      failure(e.record.errors.full_messages.join(", "))
    end
  end
end
