# frozen_string_literal: true

require "rails_helper"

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
