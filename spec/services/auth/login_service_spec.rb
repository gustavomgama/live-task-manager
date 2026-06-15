# frozen_string_literal: true

require "rails_helper"

RSpec.describe Auth::LoginService do
  subject(:service) { described_class.new }

  let!(:user) { create(:user, password: "Password1!") }

  before do
    Current.organization = user.organization
    Current.user = user
  end

  after { Current.reset }

  describe "#call" do
    it "succeeds with valid credentials" do
      result = service.call(email: user.email, password: "Password1!")
      expect(result.success?).to be(true)
    end

    it "returns access and refresh tokens" do
      result = service.call(email: user.email, password: "Password1!")
      expect(result.data[:access_token]).to be_a(String)
      expect(result.data[:refresh_token]).to be_a(String)
    end

    it "creates a refresh token record" do
      expect { service.call(email: user.email, password: "Password1!") }
        .to change(user.refresh_tokens, :count).by(1)
    end

    it "sets Current.organization and Current.user" do
      service.call(email: user.email, password: "Password1!")
      expect(Current.user).to eq(user)
      expect(Current.organization).to eq(user.organization)
    end

    context "with invalid credentials" do
      it "fails with wrong email" do
        result = service.call(email: "wrong@example.com", password: "Password1!")
        expect(result.success?).to be(false)
        expect(result.error).to eq("Invalid email or password")
      end

      it "fails with wrong password" do
        result = service.call(email: user.email, password: "wrong")
        expect(result.success?).to be(false)
        expect(result.error).to eq("Invalid email or password")
      end
    end
  end
end
