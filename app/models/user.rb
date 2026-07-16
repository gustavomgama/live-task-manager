# frozen_string_literal: true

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
class User < ApplicationRecord
  default_scope -> { where(organization_id: Current.organization&.id) }

  belongs_to :organization
  has_secure_password
  has_many :refresh_tokens, dependent: :destroy
  has_many :comments, foreign_key: :author_id, dependent: :destroy

  validates :email, presence: true, uniqueness: true
  validates :name, presence: true
end
