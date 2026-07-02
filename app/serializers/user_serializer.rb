# frozen_string_literal: true

class UserSerializer
  include JSONAPI::Serializer
  attributes :name, :email

  belongs_to :organization, serializer: OrganizationSerializer
end
