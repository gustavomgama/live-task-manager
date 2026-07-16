# frozen_string_literal: true

require "rails_helper"

# == Schema Information
#
# Table name: users
#
#  id              :bigint           not null, primary key
#  email           :string           not null
#  name            :string
#  password_digest :string
#  created_at      :datetime         not null
#  updated_at      :datetime         not null
#  organization_id :bigint           not null
#
# Indexes
#
#  index_users_on_email            (email) UNIQUE
#  index_users_on_organization_id  (organization_id)
#
# Foreign Keys
#
#  fk_rails_...  (organization_id => organizations.id)
#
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
