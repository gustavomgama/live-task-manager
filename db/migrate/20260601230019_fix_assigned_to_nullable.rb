# frozen_string_literal: true

class FixAssignedToNullable < ActiveRecord::Migration[8.1]
  def change
    change_column_null :tasks, :assigned_to_id, true
  end
end
