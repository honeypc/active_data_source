# frozen_string_literal: true

module ActiveDataSource
  module Query
    # Pipeline executes the ordered sequence of query steps against the model scope.
    #
    # Step order:
    #   1. PolicyScope      (authorization adapter)
    #   2. TenantScope      (multi-tenancy adapter)
    #   3. Search           (search adapter)
    #   4. Filters          (filter adapter → AR where)
    #   5. Sorting          (sort → AR order)
    #   6. Grouping         (AR group)
    #   7. Aggregates       (AR select with functions)
    #   8. Includes         (AR includes)
    #   9. Fields           (AR select sparse fieldset)
    #  10. Pagination       (pagination adapter)
    #
    # Each step may be skipped if the Context has no relevant nodes or
    # if the corresponding adapter is :none.
    #
    # @example
    #   result = Query::Pipeline.new(UserResource, context).call
    #   result.records  # => ActiveRecord::Relation or Array
    #   result.meta     # => { page:, per_page:, total:, pages: }
    class Pipeline
      # Result struct returned by the pipeline.
      Result = Data.define(:records, :meta, :aggregates, :context)

      # @param resource [Class]
      # @param context  [Query::Context]
      def initialize(resource, context)
        @resource = resource
        @context  = context
      end

      # Execute the full pipeline.
      #
      # @return [Pipeline::Result]
      def call
        config = ActiveDataSource.configuration

        scope  = base_scope
        scope  = apply_policy_scope(scope, config)
        scope  = apply_tenant_scope(scope, config)
        scope  = apply_search(scope, config)
        scope  = apply_filters(scope, config)
        scope  = apply_sorting(scope)
        scope  = apply_grouping(scope)
        agg    = extract_aggregates(scope)
        scope  = apply_includes(scope)
        scope  = apply_fields(scope)
        result = apply_pagination(scope, config)

        Result.new(
          records:    result[:records],
          meta:       result[:meta],
          aggregates: agg,
          context:    @context
        )
      end

      private

      def base_scope
        @resource.model.all
      end

      # ---------------------------------------------------------------------------
      # Step 1: Policy Scope
      # ---------------------------------------------------------------------------
      def apply_policy_scope(scope, config)
        return scope if config.authorization == :none
        return scope if @resource.skip_authorization?
        return scope unless @context.user

        adapter = load_adapter(:authorization, config.authorization)
        adapter.apply_scope(scope, @context.user, @resource)
      rescue Errors::Authorization
        raise
      rescue StandardError => e
        log_warning("PolicyScope", e)
        scope
      end

      # ---------------------------------------------------------------------------
      # Step 2: Tenant Scope
      # ---------------------------------------------------------------------------
      def apply_tenant_scope(scope, config)
        return scope if config.multi_tenancy == :none
        return scope unless @context.tenant

        adapter = load_adapter(:multi_tenancy, config.multi_tenancy)
        adapter.apply_scope(scope, @context.tenant)
      rescue StandardError => e
        log_warning("TenantScope", e)
        scope
      end

      # ---------------------------------------------------------------------------
      # Step 3: Search
      # ---------------------------------------------------------------------------
      def apply_search(scope, config)
        return scope if config.search == :none
        return scope unless @context.searching?

        adapter = load_adapter(:search, config.search)
        adapter.apply_search(scope, @context.search, @resource)
      rescue Errors::Base
        raise
      rescue StandardError => e
        log_warning("Search", e)
        scope
      end

      # ---------------------------------------------------------------------------
      # Step 4: Filters
      # ---------------------------------------------------------------------------
      def apply_filters(scope, config)
        return scope if config.search == :none
        return scope unless @context.filtered?

        adapter = load_adapter(:search, config.search)
        adapter.apply_filters(scope, @context.filters, @resource)
      rescue Errors::Base
        raise
      rescue StandardError => e
        log_warning("Filters", e)
        scope
      end

      # ---------------------------------------------------------------------------
      # Step 5: Sorting
      # ---------------------------------------------------------------------------
      def apply_sorting(scope)
        return scope unless @context.sorted?

        @context.sorts.inject(scope) do |s, sort_node|
          s.order(sort_node.field => sort_node.direction)
        end
      end

      # ---------------------------------------------------------------------------
      # Step 6: Grouping
      # ---------------------------------------------------------------------------
      def apply_grouping(scope)
        return scope unless @context.grouped?

        scope.group(@context.groups.fields)
      end

      # ---------------------------------------------------------------------------
      # Step 7: Aggregates (computed before pagination)
      # ---------------------------------------------------------------------------
      def extract_aggregates(scope)
        return {} unless @context.aggregating?

        @context.aggregates.each_with_object({}) do |node, result|
          key = node.with_field? ? "#{node.function}_#{node.field}" : node.function.to_s
          result[key] = case node.function
                        when :count then scope.count
                        when :sum   then scope.sum(node.field)
                        when :avg   then scope.average(node.field)
                        when :min   then scope.minimum(node.field)
                        when :max   then scope.maximum(node.field)
                        end
        end
      end

      # ---------------------------------------------------------------------------
      # Step 8: Includes
      # ---------------------------------------------------------------------------
      def apply_includes(scope)
        # Always apply default includes
        default_incs = @resource._ads_default_includes
        requested    = @context.including? ? @context.includes.associations.map(&:to_sym) : []
        all_includes = (default_incs + requested).uniq

        all_includes.any? ? scope.includes(all_includes) : scope
      end

      # ---------------------------------------------------------------------------
      # Step 9: Fields (sparse fieldset — only DB columns, skip computed)
      # ---------------------------------------------------------------------------
      def apply_fields(scope)
        return scope unless @context.fields_selected?

        db_fields = @context.fields.fields.select do |f|
          @resource.model_columns.key?(f)
        end

        db_fields.any? ? scope.select(db_fields) : scope
      end

      def apply_pagination(scope, config)
        if config.pagination == :none
          records = scope.to_a
          total   = records.size
          return {
            records: records,
            meta: {
              page:     @context.pagination.page,
              per_page: @context.pagination.per_page,
              total:    total,
              pages:    1
            }
          }
        end

        adapter  = load_adapter(:pagination, config.pagination)
        pag_node = @context.pagination

        adapter.paginate(scope, page: pag_node.page, per_page: pag_node.per_page)
      end

      # ---------------------------------------------------------------------------
      # Helpers
      # ---------------------------------------------------------------------------
      def load_adapter(type, name)
        ActiveDataSource.load_adapter(type, name)
      end

      def log_warning(step, error)
        ActiveDataSource.configuration.logger&.warn(
          "[ActiveDataSource] #{step} step raised #{error.class}: #{error.message}"
        )
      end
    end
  end
end
