# frozen_string_literal: true

require "rails_helper"

RSpec.describe UserSerializer do
  let(:user) { create(:user) }
  let(:serializer) { described_class.new(user) }
  let(:hash) { serializer.serializable_hash }

  it "includes the expected attributes" do
    attrs = hash[:data][:attributes]
    expect(attrs[:name]).to eq(user.name)
    expect(attrs[:email]).to eq(user.email)
  end

  it "does not include sensitive attributes" do
    attrs = hash[:data][:attributes]
    expect(attrs).not_to have_key(:password_digest)
  end
end
