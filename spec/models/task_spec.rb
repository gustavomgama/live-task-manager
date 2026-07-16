# frozen_string_literal: true

require "rails_helper"

# == Schema Information
#
# Table name: tasks
#
#  id              :bigint           not null, primary key
#  description     :text
#  due_date        :date
#  lock_version    :integer          default(0), not null
#  priority        :integer          default("low"), not null
#  status          :integer          default("pending"), not null
#  title           :string           not null
#  created_at      :datetime         not null
#  updated_at      :datetime         not null
#  assigned_to_id  :bigint
#  author_id       :bigint           not null
#  organization_id :bigint           not null
#
# Indexes
#
#  index_tasks_on_assigned_to_id              (assigned_to_id)
#  index_tasks_on_author_id                   (author_id)
#  index_tasks_on_organization_id             (organization_id)
#  index_tasks_on_organization_id_and_status  (organization_id,status)
#  index_tasks_on_priority                    (priority)
#  index_tasks_on_status                      (status)
#
# Foreign Keys
#
#  fk_rails_...  (assigned_to_id => users.id)
#  fk_rails_...  (author_id => users.id)
#  fk_rails_...  (organization_id => organizations.id)
#
RSpec.describe Task, type: :model do
  subject(:task) { build(:task) }

  describe "associations" do
    it { is_expected.to belong_to(:organization) }
    it { is_expected.to belong_to(:author).class_name("User") }
    it { is_expected.to belong_to(:assigned_to).class_name("User").optional }
  end

  describe "validations" do
    it { is_expected.to validate_presence_of(:title) }
  end

  describe "enums" do
    it do
      is_expected.to define_enum_for(:status)
        .with_values(pending: 0, in_progress: 1, done: 2, archived: 3)
    end

    it do
      is_expected.to define_enum_for(:priority)
        .with_values(low: 0, medium: 1, high: 2, urgent: 3)
    end
  end

  describe "default_scope" do
    it "filters by Current.organization" do
      org1 = create(:organization)
      org2 = create(:organization)
      user1 = create(:user, organization: org1)
      user2 = create(:user, organization: org2)

      task1 = create(:task, organization: org1, author: user1)
      create(:task, organization: org2, author: user2)

      Current.organization = org1
      expect(described_class.all).to contain_exactly(task1)
    end
  end

  describe "optimistic locking" do
    it "has lock_version column" do
      expect(task).to respond_to(:lock_version)
    end
  end

  describe "factory" do
    it { is_expected.to be_valid }
  end

  describe "broadcasts" do
    let(:user) { create(:user) }
    let(:org) { user.organization }

    it "broadcasts on create" do
      expect {
        create(:task, organization: org, author: user)
      }.to have_broadcasted_to("tasks:org_#{org.id}")
    end

    it "broadcasts on update" do
      task = create(:task, organization: org, author: user)
      expect {
        task.update!(title: "Updated")
      }.to have_broadcasted_to("tasks:org_#{org.id}")
    end

    it "broadcasts on destroy" do
      task = create(:task, organization: org, author: user)
      expect {
        task.destroy!
      }.to have_broadcasted_to("tasks:org_#{org.id}")
    end
  end
end
