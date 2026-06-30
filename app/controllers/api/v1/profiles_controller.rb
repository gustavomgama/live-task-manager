# frozen_string_literal: true

module Api
  module V1
    class ProfilesController < ApplicationController
      skip_after_action :verify_authorized
      skip_after_action :verify_policy_scoped

      def show
        render json: UserSerializer.new(current_user, include: [ :organization ])
      end

      def update
        current_user.update!(profile_params)
        render json: UserSerializer.new(current_user, include: [ :organization ])
      end

      def password
        unless current_user.authenticate(params[:current_password])
          return render json: { error: "Current password is incorrect" }, status: :unauthorized
        end

        current_user.update!(
          password: params[:new_password],
          password_confirmation: params[:new_password_confirmation]
        )
        render json: { message: "Password updated" }
      end

      private

      def profile_params
        params.permit(:name, :email)
      end
    end
  end
end
