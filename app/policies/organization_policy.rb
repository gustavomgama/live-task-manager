# frozen_string_literal: true

class OrganizationPolicy < ApplicationPolicy
  def show?
    user.organization_id == record.id
  end

  def update?
    show?
  end

  def members?
    show?
  end
end
