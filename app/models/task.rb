# frozen_string_literal: true

# == Schema Information
#
# Table name: tasks
#
#  id              :bigint           not null, primary key
#  description     :text
#  due_date        :date
#  lock_version    :integer          default(0), not null
#  priority        :integer          default("low"), not null
#  status          :integer          default("pending"), not null
#  title           :string           not null
#  created_at      :datetime         not null
#  updated_at      :datetime         not null
#  assigned_to_id  :bigint
#  author_id       :bigint           not null
#  organization_id :bigint           not null
#
# Indexes
#
#  index_tasks_on_assigned_to_id              (assigned_to_id)
#  index_tasks_on_author_id                   (author_id)
#  index_tasks_on_organization_id             (organization_id)
#  index_tasks_on_organization_id_and_status  (organization_id,status)
#  index_tasks_on_priority                    (priority)
#  index_tasks_on_status                      (status)
#
# Foreign Keys
#
#  fk_rails_...  (assigned_to_id => users.id)
#  fk_rails_...  (author_id => users.id)
#  fk_rails_...  (organization_id => organizations.id)
#
class Task < ApplicationRecord
  include TaskBroadcastable

  belongs_to :organization
  belongs_to :author, class_name: "User"
  belongs_to :assigned_to, class_name: "User", optional: true
  has_many :comments, dependent: :destroy

  enum :status, { pending: 0, in_progress: 1, done: 2, archived: 3 }
  enum :priority, { low: 0, medium: 1, high: 2, urgent: 3 }

  default_scope -> { where(organization_id: Current.organization&.id) }

  validates :title, presence: true
end
