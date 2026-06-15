# frozen_string_literal: true

require "rails_helper"

RSpec.describe OrganizationPolicy do
  subject(:policy) { described_class.new(user, organization) }

  let(:organization) { create(:organization) }
  let(:user) { create(:user, organization:) }

  describe "permissions" do
    it { is_expected.to permit_action(:show) }
    it { is_expected.to permit_action(:update) }
    it { is_expected.to permit_action(:members) }

    context "when user belongs to a different org" do
      let(:other_org) { create(:organization) }
      let(:user) { create(:user, organization: other_org) }

      it { is_expected.to forbid_action(:show) }
      it { is_expected.to forbid_action(:update) }
      it { is_expected.to forbid_action(:members) }
    end
  end
end
