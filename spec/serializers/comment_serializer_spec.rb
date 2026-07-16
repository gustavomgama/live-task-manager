# frozen_string_literal: true

require "rails_helper"

RSpec.describe CommentSerializer do
  let(:comment) { create(:comment) }
  let(:serializer) { described_class.new(comment, include: [ :author ]) }
  let(:hash) { serializer.serializable_hash }

  it "includes content and created_at" do
    attrs = hash[:data][:attributes]
    expect(attrs[:content]).to eq(comment.content)
    expect(attrs[:created_at]).to be_present
  end

  it "includes the author relationship" do
    rel = hash[:data][:relationships]
    expect(rel[:author][:data][:id]).to eq(comment.author.id.to_s)
    expect(rel[:author][:data][:type]).to eq(:user)
  end

  it "includes the author resource" do
    expect(hash[:included]).to be_present
    types = hash[:included].map { |inc| inc[:type] }
    expect(types).to include(:user)
  end
end
