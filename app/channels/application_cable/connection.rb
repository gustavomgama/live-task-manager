# frozen_string_literal: true

module ApplicationCable
  class Connection < ActionCable::Connection::Base
    identified_by :current_user

    def connect
      self.current_user = find_verified_user
    end

    private

    def find_verified_user
      token = request.params[:token]
      result = JwtService.new.decode(token)
      if result.success?
        user = User.unscoped.find(result.data[:sub])
        Current.organization = user.organization
        Current.user = user
        user
      else
        reject_unauthorized_connection
      end
    rescue ActiveRecord::RecordNotFound
      reject_unauthorized_connection
    end
  end
end
