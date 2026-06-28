# frozen_string_literal: true

module ActiveDataSource
  # Controller concern — include this in any Rails controller to get full
  # DataSource capabilities with zero boilerplate.
  #
  # @example
  #   class UsersController < ApplicationController
  #     include ActiveDataSource::Controller
  #     resource UserResource
  #   end
  module Controller
    extend ActiveSupport::Concern

    included do
      class_attribute :_ads_resource_class, instance_writer: false

      # Rescue authorization errors → 403
      rescue_from Errors::Authorization do |e|
        ads_renderer.render_error(e, status: e.respond_to?(:http_status) ? e.http_status : 403)
      end

      # Rescue query/validation errors → 422
      rescue_from Errors::Base do |e|
        ads_renderer.render_error(e, status: 422)
      end

      rescue_from ActiveRecord::RecordNotFound do |e|
        config = ActiveDataSource.configuration
        if config.rescue_from_not_found
          render json: { errors: [{ code: "not_found", message: e.message }] }, status: :not_found
        else
          raise
        end
      end
    end

    class_methods do
      # Declare the Resource class for this controller.
      #
      # @param klass [Class] a subclass of ActiveDataSource::Resource
      def resource(klass)
        self._ads_resource_class = klass
      end
    end

    # =========================================================================
    # Standard REST actions
    # =========================================================================

    # GET /resources
    # Returns a paginated, filtered, sorted, searched collection.
    def index
      result = ads_execute_query
      ads_renderer.render_collection(result)
    end

    # GET /resources/:id
    def show
      record = ads_find_record
      ads_authorize!(record, :show?)
      ads_renderer.render_record(record)
    end

    # POST /resources
    def create
      ads_check_readonly!
      record = ads_resource.model.new(ads_permitted_params)
      ads_authorize!(record, :create?)

      if record.save
        ads_broadcast(:create, record)
        ads_renderer.render_record(record, status: 201)
      else
        ads_renderer.render_error(Errors::Validation.new(record, resource: ads_resource, action: :create),
                                   status: 422)
      end
    end

    # PATCH/PUT /resources/:id
    def update
      ads_check_readonly!
      record = ads_find_record
      ads_authorize!(record, :update?)

      if record.update(ads_permitted_params)
        ads_broadcast(:update, record)
        ads_renderer.render_record(record)
      else
        ads_renderer.render_error(Errors::Validation.new(record, resource: ads_resource, action: :update),
                                   status: 422)
      end
    end

    # DELETE /resources/:id
    def destroy
      ads_check_readonly!
      record = ads_find_record
      ads_authorize!(record, :destroy?)
      record.destroy!
      ads_broadcast(:destroy, record)
      head :no_content
    end

    # PATCH /resources/bulk_update
    def bulk_update
      ads_check_readonly!
      ids     = params[:ids] || []
      records = ads_resource.model.where(id: ids)
      errors  = []

      records.each do |record|
        ads_authorize!(record, :update?)
        unless record.update(ads_permitted_params)
          errors << Errors::Validation.new(record, resource: ads_resource, action: :bulk_update).to_h
        end
      end

      if errors.empty?
        render json: { success: true, updated: records.count, errors: [] }, status: :ok
      else
        render json: { success: false, updated: 0, errors: errors }, status: :unprocessable_entity
      end
    end

    # DELETE /resources/bulk_delete
    def bulk_delete
      ads_check_readonly!
      ids     = params[:ids] || []
      records = ads_resource.model.where(id: ids)

      records.each { |r| ads_authorize!(r, :destroy?) }
      count = records.count
      records.destroy_all

      render json: { success: true, deleted: count, errors: [] }, status: :ok
    end

    # GET /resources/export
    def export
      raise Errors::Base, "Export is not enabled for #{ads_resource.name}" unless ads_resource._ads_exportable

      result = ads_execute_query(paginate: false)
      records = result.records.to_a

      respond_to do |format|
        format.csv do
          send_data(ads_to_csv(records),
                    filename: "#{ads_resource.resource_name}-#{Date.current}.csv",
                    type: "text/csv")
        end
        format.json { render json: { data: records.map(&:as_json) } }
      end
    end

    # GET /resources/schema
    def schema
      ads_renderer.render_schema(ads_resource.schema)
    end

    # GET /resources/metadata
    alias metadata schema

    # GET /resources/statistics
    def statistics
      scope      = ads_resource.model.all
      statistics = {
        total:  scope.count,
        resource: ads_resource.resource_name
      }

      if ads_resource._ads_allowed_aggregates.any?
        ads_resource._ads_allowed_aggregates.each do |agg|
          fn, field = agg.split(":")
          statistics[agg] = field ? scope.public_send(fn, field) : scope.public_send(fn)
        end
      end

      render json: { data: statistics, errors: [] }
    end

    private

    # =========================================================================
    # Private helpers
    # =========================================================================

    def ads_resource
      self.class._ads_resource_class ||
        raise(Errors::Base, "No resource declared. Call `resource MyResource` in #{self.class.name}")
    end

    def ads_execute_query(paginate: true)
      context = ads_build_context
      result  = ads_resource.execute(context)

      unless paginate
        # Re-execute without pagination for exports
        unpaginated_scope = ads_resource.model.all
        result = Query::Pipeline::Result.new(
          records:    result.records.except(:limit, :offset),
          meta:       result.meta,
          aggregates: result.aggregates,
          context:    context
        )
      end

      result
    rescue ActiveRecord::StatementInvalid => e
      raise Errors::Base, "Database error: #{e.message}"
    end

    def ads_build_context
      req = Request.new(request)
      req.build_context(
        ads_resource,
        user:   ads_current_user,
        tenant: ads_current_tenant
      )
    end

    def ads_find_record
      ads_resource.model.find(params[:id])
    end

    def ads_authorize!(record, action)
      return if ads_resource.skip_authorization?

      config  = ActiveDataSource.configuration
      return if config.authorization == :none

      adapter = ActiveDataSource.load_adapter(:authorization, config.authorization)
      adapter.authorize!(ads_current_user, record, action, ads_resource)
    rescue LoadError
      # authorization adapter not loaded — skip
    end

    def ads_current_user
      method_name = ActiveDataSource.configuration.current_user_method
      respond_to?(method_name, true) ? send(method_name) : nil
    end

    def ads_current_tenant
      method_name = ActiveDataSource.configuration.current_tenant_method
      respond_to?(method_name, true) ? send(method_name) : nil
    end

    def ads_renderer
      @ads_renderer ||= Renderer.new(self, ads_resource)
    end

    def ads_permitted_params
      # Subclasses should override this to permit specific params
      params.require(ads_resource.resource_name.singularize.to_sym)
            .permit!
    rescue ActionController::ParameterMissing
      params.permit!
    end

    def ads_check_readonly!
      return unless ads_resource.readonly?

      raise Errors::Base, "#{ads_resource.name} is read-only"
    end

    def ads_broadcast(event, record)
      return unless ads_resource.broadcastable?

      if defined?(::Turbo)
        Broadcasting::TurboStream.public_send("broadcast_#{event}", record, ads_resource)
      else
        Broadcasting::ActionCable.public_send("broadcast_#{event}", record, ads_resource)
      end
    end

    def ads_to_csv(records)
      require "csv"
      return "" if records.empty?

      columns = records.first.attributes.keys
      CSV.generate(headers: true) do |csv|
        csv << columns
        records.each { |r| csv << columns.map { |c| r[c] } }
      end
    end
  end
end
