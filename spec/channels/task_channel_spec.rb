# frozen_string_literal: true

require "rails_helper"

RSpec.describe TaskChannel, type: :channel do
  let(:user) { create(:user) }

  before do
    stub_connection current_user: user
  end

  it "subscribes to the organization's task stream" do
    subscribe
    expect(subscription).to have_stream_from("tasks:org_#{user.organization_id}")
  end

  it "rejects subscription without a current_user" do
    stub_connection current_user: nil
    subscribe
    expect(subscription).to be_rejected
  end
end
