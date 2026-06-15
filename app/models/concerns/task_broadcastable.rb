# frozen_string_literal: true

module TaskBroadcastable
  extend ActiveSupport::Concern

  included do
    after_create_commit  -> { broadcast_task(:task_created) }
    after_update_commit  -> { broadcast_task(:task_updated) }
    after_destroy_commit -> { broadcast_task(:task_destroyed) }
  end

  private

  def broadcast_task(type)
    payload = if type == :task_destroyed
                { id: id }
              else
                TaskSerializer.new(self, include: [:author, :assigned_to]).serializable_hash
              end

    ActionCable.server.broadcast("tasks:org_#{organization_id}", { type:, **payload })
  end
end
