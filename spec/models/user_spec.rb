# frozen_string_literal: true

require "rails_helper"

RSpec.describe User, type: :model do
  subject(:user) { build(:user) }

  describe "associations" do
    it { is_expected.to belong_to(:organization) }
    it { is_expected.to have_many(:refresh_tokens).dependent(:destroy) }
  end

  describe "validations" do
    it { is_expected.to validate_presence_of(:email) }
    it { is_expected.to validate_presence_of(:name) }
    it { is_expected.to validate_uniqueness_of(:email) }
  end

  describe "has_secure_password" do
    it "authenticates with correct password" do
      user.save!
      expect(user.authenticate("Password1!")).to be_truthy
    end

    it "rejects incorrect password" do
      user.save!
      expect(user.authenticate("wrong")).to be_falsey
    end
  end

  describe "factory" do
    it { is_expected.to be_valid }
  end
end
