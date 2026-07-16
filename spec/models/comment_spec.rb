# frozen_string_literal: true

require "rails_helper"

# == Schema Information
#
# Table name: comments
#
#  id              :bigint           not null, primary key
#  content         :text             not null
#  created_at      :datetime         not null
#  updated_at      :datetime         not null
#  author_id       :bigint           not null
#  organization_id :bigint           not null
#  task_id         :bigint           not null
#
# Indexes
#
#  index_comments_on_author_id        (author_id)
#  index_comments_on_created_at       (created_at)
#  index_comments_on_organization_id  (organization_id)
#  index_comments_on_task_id          (task_id)
#
# Foreign Keys
#
#  fk_rails_...  (author_id => users.id)
#  fk_rails_...  (organization_id => organizations.id)
#  fk_rails_...  (task_id => tasks.id)
#
RSpec.describe Comment, type: :model do
  subject(:comment) { build(:comment) }

  describe "associations" do
    it { is_expected.to belong_to(:task) }
    it { is_expected.to belong_to(:author).class_name("User") }
    it { is_expected.to belong_to(:organization) }
  end

  describe "validations" do
    it { is_expected.to validate_presence_of(:content) }
  end

  describe "default_scope" do
    it "filters by Current.organization" do
      org1 = create(:organization)
      org2 = create(:organization)
      user1 = create(:user, organization: org1)
      user2 = create(:user, organization: org2)
      task1 = create(:task, organization: org1, author: user1)
      task2 = create(:task, organization: org2, author: user2)

      create(:comment, task: task1, author: user1, organization: org1)
      create(:comment, task: task2, author: user2, organization: org2)

      Current.organization = org1
      expect(described_class.all).to contain_exactly(have_attributes(organization_id: org1.id))
    end
  end

  describe "factory" do
    it { is_expected.to be_valid }
  end
end
