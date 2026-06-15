# frozen_string_literal: true

require "rails_helper"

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
