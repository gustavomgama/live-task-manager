# frozen_string_literal: true

module Api
  module V1
    class AuthController < ApplicationController
      skip_before_action :authenticate_request, only: %i[register login refresh logout]
      skip_after_action :verify_authorized
      skip_after_action :verify_policy_scoped

      def register
        result = Auth::RegisterService.new.call(
          org_name: params[:org_name],
          name: params[:name],
          email: params[:email],
          password: params[:password]
        )

        if result.success?
          render json: {
            user: { id: result.data[:user].id, name: result.data[:user].name, email: result.data[:user].email },
            organization: { id: result.data[:organization].id, name: result.data[:organization].name },
            access_token: result.data[:access_token],
            refresh_token: result.data[:refresh_token]
          }, status: :created
        else
          render json: { error: result.error }, status: :unprocessable_content
        end
      end

      def login
        result = Auth::LoginService.new.call(
          email: params[:email],
          password: params[:password]
        )

        if result.success?
          render json: {
            user: { id: result.data[:user].id, name: result.data[:user].name, email: result.data[:user].email },
            organization: { id: result.data[:organization].id, name: result.data[:organization].name },
            access_token: result.data[:access_token],
            refresh_token: result.data[:refresh_token]
          }
        else
          render json: { error: result.error }, status: :unauthorized
        end
      end

      def refresh
        result = Auth::RefreshService.new.call(refresh_token_raw: params[:refresh_token])
        if result.success?
          render json: {
            access_token: result.data[:access_token],
            refresh_token: result.data[:refresh_token]
          }
        else
          render json: { error: result.error }, status: :unauthorized
        end
      end

      def logout
        digest = Digest::SHA256.hexdigest(params[:refresh_token])
        RefreshToken.find_by(token_digest: digest)&.update!(revoked_at: Time.current)
        render json: { message: "Logged out" }
      end
    end
  end
end
