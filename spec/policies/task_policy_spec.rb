# frozen_string_literal: true

require "rails_helper"

RSpec.describe TaskPolicy do
  subject(:policy) { described_class.new(user, task) }

  let(:organization) { create(:organization) }
  let(:user) { create(:user, organization: organization) }
  let(:task) { create(:task, organization: organization, author: user) }

  describe "permissions" do
    it { is_expected.to permit_action(:index) }
    it { is_expected.to permit_action(:show) }
    it { is_expected.to permit_action(:create) }
    it { is_expected.to permit_action(:update) }
    it { is_expected.to permit_action(:destroy) }

    context "when user belongs to a different organization" do
      let(:other_org) { create(:organization) }
      let(:user) { create(:user, organization: other_org) }

      it { is_expected.to forbid_action(:show) }
      it { is_expected.to forbid_action(:update) }
      it { is_expected.to forbid_action(:destroy) }
    end
  end

  describe "Scope" do
    it "resolves to tasks in the user's organization" do
      other_org = create(:organization)
      other_user = create(:user, organization: other_org)
      create(:task, organization: other_org, author: other_user)
      task # create the task in user's org

      Current.organization = user.organization
      scope = described_class::Scope.new(user, Task.all)
      expect(scope.resolve).to contain_exactly(task)
    ensure
      Current.reset
    end
  end
end
