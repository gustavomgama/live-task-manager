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

        result.success? ? auth_success(result, status: :created) : error_response(result, :unprocessable_content)
      end

      def login
        result = Auth::LoginService.new.call(email: params[:email], password: params[:password])
        result.success? ? auth_success(result) : error_response(result, :unauthorized)
      end

      def refresh
        result = Auth::RefreshService.new.call(refresh_token_raw: params[:refresh_token])
        if result.success?
          render json: result.data.slice(:access_token, :refresh_token)
        else
          error_response(result, :unauthorized)
        end
      end

      def logout
        digest = Digest::SHA256.hexdigest(params[:refresh_token])
        RefreshToken.find_by(token_digest: digest)&.update!(revoked_at: Time.current)
        render json: { message: "Logged out" }
      end

      private

      def auth_success(result, status: :ok)
        render json: {
          user: result.data[:user].slice(:id, :name, :email),
          organization: result.data[:organization].slice(:id, :name),
          access_token: result.data[:access_token],
          refresh_token: result.data[:refresh_token]
        }, status:
      end

      def error_response(result, status)
        render json: { error: result.error }, status:
      end
    end
  end
end
