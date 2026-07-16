# frozen_string_literal: true

module Api
  module V1
    class TasksController < ApplicationController
      before_action :set_task, only: [ :show, :update, :destroy ]
      skip_after_action :verify_authorized, only: :index
      skip_after_action :verify_policy_scoped, except: :index

      def index
        tasks = policy_scope(Task)
        tasks = tasks.where(status: params[:status]) if params[:status].present?
        tasks = tasks.where(priority: params[:priority]) if params[:priority].present?
        tasks = tasks.where(assigned_to_id: params[:assigned_to_id]) if params[:assigned_to_id].present?
        tasks = tasks.where(due_date: params[:due_date]) if params[:due_date].present?
        tasks = tasks.where("title ILIKE ?", "%#{params[:q]}%") if params[:q].present?
        tasks = tasks.order(created_at: :desc)

        pagy = Pagy::Offset.new(
          count: tasks.count,
          limit: params.fetch(:limit, 20).to_i.clamp(1, 100),
          page: params.fetch(:page, 1).to_i
        )
        records = pagy.records(tasks)

        render json: TaskSerializer.new(records, include: [ :author, :assigned_to ])
                               .serializable_hash
                               .merge(meta: { page: pagy.page, limit: pagy.limit, count: pagy.count, pages: pagy.pages })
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
    end
  end
end
