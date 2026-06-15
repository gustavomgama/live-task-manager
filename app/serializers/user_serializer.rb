# frozen_string_literal: true

class UserSerializer < ApplicationSerializer
  attributes :name, :email

  belongs_to :organization, serializer: OrganizationSerializer
end
