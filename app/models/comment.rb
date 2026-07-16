# frozen_string_literal: true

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
class Comment < ApplicationRecord
  include CommentBroadcastable

  default_scope -> { where(organization_id: Current.organization&.id) }

  belongs_to :task
  belongs_to :author, class_name: "User"
  belongs_to :organization

  validates :content, presence: true
end
