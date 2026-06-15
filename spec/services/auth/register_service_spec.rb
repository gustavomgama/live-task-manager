# frozen_string_literal: true

require "rails_helper"

RSpec.describe Auth::RegisterService do
  subject(:service) { described_class.new }

  let(:valid_params) do
    { org_name: "NewOrg", name: "Alice", email: "alice@example.com", password: "Password1!" }
  end

  describe "#call" do
    it "creates an organization" do
      expect { service.call(**valid_params) }
        .to change(Organization, :count).by(1)
    end

    it "creates a user belonging to the organization" do
      result = service.call(**valid_params)
      expect(result.data[:user].organization).to eq(result.data[:organization])
    end

    it "returns access and refresh tokens" do
      result = service.call(**valid_params)
      expect(result.data[:access_token]).to be_a(String)
      expect(result.data[:refresh_token]).to be_a(String)
    end

    it "stores a refresh token digest" do
      result = service.call(**valid_params)
      user = result.data[:user]
      expect(user.refresh_tokens.active.count).to eq(1)
    end

    context "when params are invalid" do
      it "fails when email is missing" do
        result = service.call(**valid_params.merge(email: ""))
        expect(result.success?).to be(false)
        expect(result.error).to be_present
      end

      it "fails when org_name is missing" do
        result = service.call(**valid_params.merge(org_name: ""))
        expect(result.success?).to be(false)
        expect(result.error).to be_present
      end

      it "fails when duplicate email" do
        service.call(**valid_params)
        result = service.call(**valid_params)
        expect(result.success?).to be(false)
      end
    end
  end
end
