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
RSpec.describe TaskSerializer do
  let(:task) { create(:task) }
  let(:serializer) { described_class.new(task, include: [ :author, :assigned_to ]) }
  let(:hash) { serializer.serializable_hash }

  it "includes the expected attributes" do
    attrs = hash[:data][:attributes]
    expect(attrs[:title]).to eq(task.title)
    expect(attrs[:description]).to eq(task.description)
    expect(attrs[:status]).to eq(task.status)
    expect(attrs[:priority]).to eq(task.priority)
    expect(attrs[:lock_version]).to eq(task.lock_version)
  end

  it "includes the author relationship" do
    rel = hash[:data][:relationships]
    expect(rel[:author][:data][:id]).to eq(task.author.id.to_s)
    expect(rel[:author][:data][:type]).to eq(:user)
  end

  it "includes the assigned_to relationship" do
    rel = hash[:data][:relationships]
    expect(rel[:assigned_to][:data]).to be_nil
  end

  it "includes related resources" do
    expect(hash[:included]).to be_present
    types = hash[:included].map { |inc| inc[:type] }
    expect(types).to include(:user)
  end
end
