# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Api::V1::Tasks", type: :request do
  let(:user) { create(:user) }
  let(:headers) { auth_headers(user) }

  before do
    Current.organization = user.organization
    Current.user = user
  end

  after { Current.reset }

  describe "GET /api/v1/tasks" do
    let!(:task) { create(:task, organization: user.organization, author: user) }

    it "returns the user's tasks" do
      get "/api/v1/tasks", headers: headers
      expect(response).to have_http_status(:ok)
      expect(json["data"].size).to eq(1)
    end

    it "does not include other orgs' tasks" do
      other_org = create(:organization)
      other_user = create(:user, organization: other_org)
      create(:task, organization: other_org, author: other_user)
      get "/api/v1/tasks", headers: headers
      expect(json["data"].size).to eq(1)
    end

    it "includes pagination metadata" do
      get "/api/v1/tasks", headers: headers
      expect(json["meta"]).to include("page", "limit", "count", "pages")
      expect(json["meta"]["count"]).to eq(1)
    end

    it "filters by status" do
      create(:task, organization: user.organization, author: user, status: :done)
      get "/api/v1/tasks", headers: headers, params: { status: "done" }
      expect(json["data"].size).to eq(1)
      expect(json["data"].first["attributes"]["status"]).to eq("done")
    end

    it "filters by priority" do
      create(:task, organization: user.organization, author: user, priority: :high)
      get "/api/v1/tasks", headers: headers, params: { priority: "high" }
      expect(json["data"].size).to eq(1)
      expect(json["data"].first["attributes"]["priority"]).to eq("high")
    end

    it "filters by assigned_to_id" do
      assigned = create(:user, organization: user.organization)
      create(:task, organization: user.organization, author: user, assigned_to: assigned)
      get "/api/v1/tasks", headers: headers, params: { assigned_to_id: assigned.id }
      expect(json["data"].size).to eq(1)
      expect(json["data"].first["relationships"]["assigned_to"]["data"]["id"]).to eq(assigned.id.to_s)
    end

    it "searches by title" do
      create(:task, organization: user.organization, author: user, title: "Special report")
      get "/api/v1/tasks", headers: headers, params: { q: "Special" }
      expect(json["data"].size).to eq(1)
      expect(json["data"].first["attributes"]["title"]).to eq("Special report")
    end
  end

  describe "GET /api/v1/tasks/:id" do
    let!(:task) { create(:task, organization: user.organization, author: user) }

    it "returns the task" do
      get "/api/v1/tasks/#{task.id}", headers: headers
      expect(response).to have_http_status(:ok)
      expect(json["data"]["attributes"]["title"]).to eq(task.title)
    end

    it "returns 404 for a task in another org" do
      other_task = create(:task)
      get "/api/v1/tasks/#{other_task.id}", headers: headers
      expect(response).to have_http_status(:not_found)
    end
  end

  describe "POST /api/v1/tasks" do
    let(:task_params) { { title: "New task", description: "Desc", priority: "high" } }

    it "creates a task" do
      expect {
        post "/api/v1/tasks", params: { task: task_params }, headers: headers, as: :json
      }.to change(Task, :count).by(1)
      expect(response).to have_http_status(:created)
    end

    it "sets the author to current user" do
      post "/api/v1/tasks", params: { task: task_params }, headers: headers, as: :json
      expect(json["data"]["relationships"]["author"]["data"]["id"]).to eq(user.id.to_s)
    end

    it "returns 422 with invalid params" do
      post "/api/v1/tasks", params: { task: { title: "" } }, headers: headers, as: :json
      expect(response).to have_http_status(:unprocessable_content)
    end
  end

  describe "PATCH /api/v1/tasks/:id" do
    let!(:task) { create(:task, organization: user.organization, author: user) }

    it "updates the task" do
      patch "/api/v1/tasks/#{task.id}",
            params: { task: { title: "Updated" } },
            headers: headers,
            as: :json
      expect(response).to have_http_status(:ok)
      expect(task.reload.title).to eq("Updated")
    end
  end

  describe "DELETE /api/v1/tasks/:id" do
    let!(:task) { create(:task, organization: user.organization, author: user) }

    it "deletes the task" do
      expect { delete "/api/v1/tasks/#{task.id}", headers: headers }
        .to change(Task, :count).by(-1)
      expect(response).to have_http_status(:no_content)
    end
  end

  describe "authentication" do
    it "returns 401 without a token" do
      get "/api/v1/tasks"
      expect(response).to have_http_status(:unauthorized)
    end

    it "returns 401 with a token for a deleted user" do
      user_id = 9_999_999
      token = JWT.encode(
        { sub: user_id, org_id: 1, exp: 15.minutes.from_now.to_i, type: "access" },
        JwtService::SECRET,
        "HS256"
      )
      get "/api/v1/tasks", headers: { "Authorization" => "Bearer #{token}" }
      expect(response).to have_http_status(:unauthorized)
      expect(json["error"]).to eq("User not found")
    end
  end
end
