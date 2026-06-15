# frozen_string_literal: true

class TaskSerializer < ApplicationSerializer
  attributes :title, :description, :status, :priority, :due_date, :lock_version, :created_at, :updated_at

  belongs_to :author, serializer: UserSerializer
  belongs_to :assigned_to, serializer: UserSerializer
end
