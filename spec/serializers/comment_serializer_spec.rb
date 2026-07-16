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
