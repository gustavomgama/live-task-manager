# frozen_string_literal: true

module CommentBroadcastable
  extend ActiveSupport::Concern

  included do
    after_create_commit -> { broadcast_comment }
  end

  private

  def broadcast_comment
    payload = CommentSerializer.new(self, include: [ :author ]).serializable_hash
    ActionCable.server.broadcast("tasks:org_#{organization_id}", { type: :comment_created, **payload })
  end
end
