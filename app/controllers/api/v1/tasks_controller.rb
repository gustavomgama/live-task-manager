# frozen_string_literal: true

module Api
  module V1
    class TasksController < ApplicationController
      before_action :set_task, only: [ :show, :update, :destroy ]
      skip_after_action :verify_authorized, only: :index
      skip_after_action :verify_policy_scoped, except: :index

      def index
        tasks = policy_scope(Task)
        tasks = filter_by_status(tasks)
        tasks = filter_by_priority(tasks)
        tasks = filter_by_assigned(tasks)
        tasks = filter_by_due_date(tasks)
        tasks = filter_by_search(tasks)
        tasks = tasks.order(created_at: :desc)

        pagy = Pagy::Offset.new(
          count: tasks.count,
          limit: params.fetch(:limit, 20).to_i.clamp(1, 100),
          page: params.fetch(:page, 1).to_i
        )
        records = pagy.records(tasks)

        render json: TaskSerializer.new(records, include: [ :author, :assigned_to ])
                               .serializable_hash
                               .merge(meta: pagy_metadata(pagy))
      end

      def show
        authorize @task
        render json: TaskSerializer.new(@task, include: [ :author, :assigned_to ])
      end

      def create
        task = Current.organization.tasks.build(task_params.merge(author: Current.user))
        authorize task
        task.save!
        render json: TaskSerializer.new(task, include: [ :author, :assigned_to ]), status: :created
      end

      def update
        authorize @task
        @task.update!(task_params)
        render json: TaskSerializer.new(@task, include: [ :author, :assigned_to ])
      end

      def destroy
        authorize @task
        @task.destroy!
        head :no_content
      end

      private

      def task_params
        params.require(:task).permit(:title, :description, :status, :priority, :due_date, :assigned_to_id)
      end

      def set_task
        @task = Task.find(params[:id])
      end

      def filter_by_status(tasks)
        params[:status].present? ? tasks.where(status: params[:status]) : tasks
      end

      def filter_by_priority(tasks)
        params[:priority].present? ? tasks.where(priority: params[:priority]) : tasks
      end

      def filter_by_assigned(tasks)
        params[:assigned_to_id].present? ? tasks.where(assigned_to_id: params[:assigned_to_id]) : tasks
      end

      def filter_by_due_date(tasks)
        return tasks unless params[:due_date].present?

        tasks.where(due_date: params[:due_date])
      end

      def filter_by_search(tasks)
        params[:q].present? ? tasks.where("title ILIKE ?", "%#{params[:q]}%") : tasks
      end

      def pagy_metadata(pagy)
        {
          page: pagy.page,
          limit: pagy.limit,
          count: pagy.count,
          pages: pagy.pages
        }
      end
    end
  end
end
