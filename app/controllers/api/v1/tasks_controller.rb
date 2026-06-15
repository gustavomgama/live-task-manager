# frozen_string_literal: true
module Api
  module V1
    class TasksController < ApplicationController
      before_action :set_task, only: [:show, :update, :destroy]

      def index
        tasks = policy_scope(Task)
        render json: tasks
      end

      def show
        authorize @task
        render json: @task
      end

      def create
        task = Current.organization.tasks.build(task_params.merge(author: Current.user))
        authorize task
        task.save!
        render json: task, status: :created
      end

      def update
        authorize @task
        @task.update!(task_params)
        render json: @task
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
