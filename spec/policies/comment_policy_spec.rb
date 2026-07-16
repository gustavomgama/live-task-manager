# frozen_string_literal: true

require "rails_helper"

RSpec.describe CommentPolicy do
  subject(:policy) { described_class.new(user, comment) }

  let(:organization) { create(:organization) }
  let(:user) { create(:user, organization: organization) }
  let(:task) { create(:task, organization: organization, author: user) }
  let(:comment) { create(:comment, task:, author: user, organization: organization) }

  describe "permissions" do
    it { is_expected.to permit_action(:index) }
    it { is_expected.to permit_action(:create) }

    context "when user belongs to a different organization" do
      let(:other_org) { create(:organization) }
      let(:user) { create(:user, organization: other_org) }

      it { is_expected.to forbid_action(:index) }
    end
  end

  describe "Scope" do
    it "resolves to comments in the user's organization" do
      other_org = create(:organization)
      other_user = create(:user, organization: other_org)
      other_task = create(:task, organization: other_org, author: other_user)
      create(:comment, task: other_task, author: other_user, organization: other_org)
      comment # create the comment in user's org

      Current.organization = user.organization
      scope = described_class::Scope.new(user, Comment.all)
      expect(scope.resolve).to contain_exactly(comment)
    ensure
      Current.reset
    end
  end
end
