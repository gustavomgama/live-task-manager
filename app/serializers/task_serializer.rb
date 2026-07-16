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
class TaskSerializer
  include JSONAPI::Serializer
  attributes :title, :description, :status, :priority, :due_date, :lock_version, :created_at, :updated_at

  belongs_to :author, serializer: UserSerializer
  belongs_to :assigned_to, serializer: UserSerializer
end
