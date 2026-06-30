# frozen_string_literal: true

class TaskPolicy < ApplicationPolicy
  def allow?
    user.organization_id == record.organization_id
  end

  def index?   = allow?
  def show?    = allow?
  def create?  = true
  def update?  = allow?
  def destroy? = allow?
end
