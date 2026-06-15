# frozen_string_literal: true
module Api
  module V1
    class TasksController < ApplicationController
      before_action :set_task, only: [:show, :update, :destroy]

      def index
        tasks = policy_scope(Task)
        render json: TaskSerializer.new(tasks, include: [:author, :assigned_to])
      end

      def show
        authorize @task
        render json: TaskSerializer.new(@task, include: [:author, :assigned_to])
      end

      def create
        task = Current.organization.tasks.build(task_params.merge(author: Current.user))
        authorize task
        task.save!
        render json: TaskSerializer.new(task, include: [:author, :assigned_to]), status: :created
      end

      def update
        authorize @task
        @task.update!(task_params)
        render json: TaskSerializer.new(@task, include: [:author, :assigned_to])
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
