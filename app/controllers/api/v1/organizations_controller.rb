# frozen_string_literal: true

module Api
  module V1
    class OrganizationsController < ApplicationController
      skip_after_action :verify_policy_scoped

      def show
        authorize current_user.organization
        render json: OrganizationSerializer.new(current_user.organization)
      end

      def update
        authorize current_user.organization
        current_user.organization.update!(org_params)
        render json: OrganizationSerializer.new(current_user.organization)
      end

      def members
        authorize current_user.organization, :show?
        users = User.order(created_at: :asc)
        render json: UserSerializer.new(users, include: [ :organization ])
      end

      private

      def org_params
        params.permit(:name)
      end
    end
  end
end
