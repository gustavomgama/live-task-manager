# frozen_string_literal: true

class CommentPolicy < ApplicationPolicy
  def index?   = user.organization_id == record.organization_id
  def create?  = true
end
