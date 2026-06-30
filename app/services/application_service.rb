# frozen_string_literal: true

class ApplicationService
  Result = Struct.new(:success?, :data, :error, keyword_init: true)

  private

  def success(data = {})
    Result.new(success?: true, data:)
  end

  def failure(error)
    Result.new(success?: false, error:)
  end
end
