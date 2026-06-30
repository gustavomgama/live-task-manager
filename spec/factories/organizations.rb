# frozen_string_literal: true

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
FactoryBot.define do
  factory :organization do
    name { "Test Org #{SecureRandom.hex(4)}" }
    sequence(:slug) { |n| "test-org-#{n}" }
  end
end
