# frozen_string_literal: true

class TaskChannel < ApplicationCable::Channel
  def subscribed
    return reject if current_user.nil?

    stream_from "tasks:org_#{current_user.organization_id}"
  end
end
