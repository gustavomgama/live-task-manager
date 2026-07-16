# frozen_string_literal: true

module Api
  module V1
    class CommentsController < ApplicationController
      before_action :set_task
      skip_after_action :verify_authorized, only: :index
      skip_after_action :verify_policy_scoped, except: :index

      def index
        comments = policy_scope(Comment).where(task: @task).order(created_at: :desc)
        render json: CommentSerializer.new(comments, include: [ :author ]).serializable_hash
      end

      def create
        comment = @task.comments.build(comment_params.merge(author: Current.user, organization: Current.organization))
        authorize comment
        comment.save!
        render json: CommentSerializer.new(comment, include: [ :author ]), status: :created
      end

      private

      def set_task
        @task = Task.find(params[:task_id])
      end

      def comment_params
        params.require(:comment).permit(:content)
      end
    end
  end
end
