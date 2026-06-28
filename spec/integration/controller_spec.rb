# frozen_string_literal: true

require "spec_helper"
require_relative "../support/shared_contexts"
require "action_controller"
require "ransack"

# Dummy controller class for testing
class TestUsersController < ActionController::Base
  include ActiveDataSource::Controller
  resource UserResource

  # Mock request/response methods for testing inside standalone RSpec
  attr_accessor :request, :response, :params

  def initialize(request, params = {})
    super()
    @request = request
    @params  = ActionController::Parameters.new(params)
  end

  # Override render to capture rendered json and status
  def render(options = {})
    @rendered_json = options[:json]
    @rendered_status = normalize_status(options[:status] || :ok)
    @rendered_content_type = options[:content_type]
  end

  def head(status, _options = {})
    @rendered_status = normalize_status(status)
    @rendered_json = nil
  end

  attr_reader :rendered_json, :rendered_status, :rendered_content_type

  private

  def normalize_status(status)
    case status
    when :ok then 200
    when :created then 201
    when :no_content then 204
    when :unprocessable_entity then 422
    when :not_found then 404
    when :forbidden then 403
    else status
    end
  end

  private

  # Mock permitted params callback
  def ads_permitted_params
    params.require(:user).permit(:name, :email, :status, :age, :organization_id)
  end
end

RSpec.describe "ActiveDataSource::Controller Integration" do
  let(:request) { double("Request", url: "http://test.host/users", parameters: {}, query_parameters: {}, env: {}) }

  before do
    ActiveDataSource.configure do |c|
      c.search = :ransack
    end

    # Clear out any existing database records
    User.delete_all
    Organization.delete_all

    # Setup database records
    @org = Organization.create!(name: "ACME Corp", code: "acme")
    @user1 = User.create!(name: "Alice Johnson", email: "alice@example.com", status: "active", age: 30, organization: @org)
    @user2 = User.create!(name: "Bob Smith", email: "bob@example.com", status: "inactive", age: 40, organization: @org)
  end

  describe "#index" do
    it "renders a paginated JSON list of users" do
      controller = TestUsersController.new(request)
      controller.index

      expect(controller.rendered_status).to eq(200)
      expect(controller.rendered_json).to be_a(Hash)
      expect(controller.rendered_json[:data]).to be_an(Array)
      expect(controller.rendered_json[:data].size).to eq(2)
      expect(controller.rendered_json[:meta][:total]).to eq(2)
    end

    it "applies filtering parameters correctly" do
      params = { filter: { status: { eq: "active" } } }
      allow(request).to receive(:parameters).and_return(params.with_indifferent_access)
      controller = TestUsersController.new(request, params)
      controller.index

      expect(controller.rendered_json[:data].size).to eq(1)
      expect(controller.rendered_json[:data].first["name"]).to eq("Alice Johnson")
    end

    it "applies sorting parameters correctly" do
      params = { sort: "-name" }
      allow(request).to receive(:parameters).and_return(params.with_indifferent_access)
      controller = TestUsersController.new(request, params)
      controller.index

      # First record should be Bob (name starts with B, Alice starts with A)
      expect(controller.rendered_json[:data].first["name"]).to eq("Bob Smith")
    end

    it "returns the metadata/schema structures" do
      controller = TestUsersController.new(request)
      controller.schema

      expect(controller.rendered_status).to eq(200)
      expect(controller.rendered_json[:resource]).to eq("UserResource")
      expect(controller.rendered_json[:fields]).to be_an(Array)
    end
  end

  describe "#show" do
    it "renders a single record" do
      params = { id: @user1.id }
      controller = TestUsersController.new(request, params)
      # Stub find record
      allow(controller).to receive(:params).and_return(ActionController::Parameters.new(params))
      controller.show

      expect(controller.rendered_status).to eq(200)
      expect(controller.rendered_json[:data]["name"]).to eq("Alice Johnson")
    end
  end

  describe "#create" do
    it "creates a new record and returns 201 Created status" do
      params = { user: { name: "Charlie Brown", email: "charlie@example.com", status: "active", age: 25 } }
      controller = TestUsersController.new(request, params)
      allow(controller).to receive(:params).and_return(ActionController::Parameters.new(params))

      expect {
        controller.create
      }.to change(User, :count).by(1)

      expect(controller.rendered_status).to eq(201)
      expect(controller.rendered_json[:data]["name"]).to eq("Charlie Brown")
    end

    it "renders errors when validation fails" do
      params = { user: { name: "", email: "invalid", status: "active" } }
      controller = TestUsersController.new(request, params)
      allow(controller).to receive(:params).and_return(ActionController::Parameters.new(params))

      expect {
        controller.create
      }.not_to change(User, :count)

      expect(controller.rendered_status).to eq(422)
      expect(controller.rendered_json[:errors]).not_to be_empty
    end
  end

  describe "#update" do
    it "updates an existing record" do
      params = { id: @user1.id, user: { name: "Alice Smith" } }
      controller = TestUsersController.new(request, params)
      allow(controller).to receive(:params).and_return(ActionController::Parameters.new(params))

      controller.update

      expect(controller.rendered_status).to eq(200)
      expect(@user1.reload.name).to eq("Alice Smith")
    end
  end

  describe "#destroy" do
    it "deletes the record" do
      params = { id: @user1.id }
      controller = TestUsersController.new(request, params)
      allow(controller).to receive(:params).and_return(ActionController::Parameters.new(params))

      expect {
        controller.destroy
      }.to change(User, :count).by(-1)
    end
  end
end
