# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Api::V1::Comments", type: :request do
  let(:user) { create(:user) }
  let(:task) { create(:task, organization: user.organization, author: user) }
  let(:headers) { auth_headers(user) }

  before do
    Current.organization = user.organization
    Current.user = user
  end

  after { Current.reset }

  describe "GET /api/v1/tasks/:task_id/comments" do
    let!(:comment) { create(:comment, task:, author: user, organization: user.organization) }

    it "returns comments for the task" do
      get "/api/v1/tasks/#{task.id}/comments", headers: headers
      expect(response).to have_http_status(:ok)
      expect(json["data"].size).to eq(1)
      expect(json["data"].first["attributes"]["content"]).to eq(comment.content)
    end

    it "returns 404 for a task in another org" do
      other_task = create(:task)
      get "/api/v1/tasks/#{other_task.id}/comments", headers: headers
      expect(response).to have_http_status(:not_found)
    end

    it "includes the author" do
      get "/api/v1/tasks/#{task.id}/comments", headers: headers
      expect(json["included"].first["type"]).to eq("user")
    end
  end

  describe "POST /api/v1/tasks/:task_id/comments" do
    let(:comment_params) { { content: "New comment" } }

    it "creates a comment" do
      expect {
        post "/api/v1/tasks/#{task.id}/comments",
             params: { comment: comment_params },
             headers: headers,
             as: :json
      }.to change(Comment, :count).by(1)
      expect(response).to have_http_status(:created)
    end

    it "sets the author to current user" do
      post "/api/v1/tasks/#{task.id}/comments",
           params: { comment: comment_params },
           headers: headers,
           as: :json
      expect(json["data"]["relationships"]["author"]["data"]["id"]).to eq(user.id.to_s)
    end

    it "returns 422 with invalid params" do
      post "/api/v1/tasks/#{task.id}/comments",
           params: { comment: { content: "" } },
           headers: headers,
           as: :json
      expect(response).to have_http_status(:unprocessable_content)
    end

    it "returns 401 without a token" do
      post "/api/v1/tasks/#{task.id}/comments",
           params: { comment: comment_params },
           as: :json
      expect(response).to have_http_status(:unauthorized)
    end
  end
end
