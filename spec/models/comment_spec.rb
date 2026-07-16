# frozen_string_literal: true

require "rails_helper"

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
end
