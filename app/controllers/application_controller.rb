# frozen_string_literal: true

class ApplicationController < ActionController::API
  include Pundit::Authorization
  before_action :authenticate_request
  after_action :verify_authorized
  after_action :verify_policy_scoped

  rescue_from Pundit::NotAuthorizedError, with: :forbidden

  def current_user
    @current_user
  end

  private

  def forbidden
    render json: { error: "Forbidden" }, status: :forbidden
  end

  def authenticate_request
    header = request.headers["Authorization"]
    token = header&.split(" ")&.last
    return render json: { error: "Missing token" }, status: :unauthorized unless token

    result = JwtService.new.decode(token)
    return render json: { error: result.error }, status: :unauthorized unless result.success?

    @current_user = User.unscoped.find(result.data[:sub])
    Current.organization = @current_user.organization
    Current.user = @current_user
  rescue ActiveRecord::RecordNotFound
    render json: { error: "User not found" }, status: :unauthorized
  end
end
