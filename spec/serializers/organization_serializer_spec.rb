# frozen_string_literal: true

require "rails_helper"

# == Schema Information
#
# Table name: organizations
#
#  id         :bigint           not null, primary key
#  name       :string
#  slug       :string
#  created_at :datetime         not null
#  updated_at :datetime         not null
#
# Indexes
#
#  index_organizations_on_name  (name) UNIQUE
#  index_organizations_on_slug  (slug) UNIQUE
#
RSpec.describe OrganizationSerializer do
  let(:organization) { create(:organization) }
  let(:serializer) { described_class.new(organization) }
  let(:hash) { serializer.serializable_hash }

  it "includes the expected attributes" do
    attrs = hash[:data][:attributes]
    expect(attrs[:name]).to eq(organization.name)
    expect(attrs[:slug]).to eq(organization.slug)
  end
end
