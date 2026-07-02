# frozen_string_literal: true

class OrganizationSerializer
  include JSONAPI::Serializer
  attributes :name, :slug
end
