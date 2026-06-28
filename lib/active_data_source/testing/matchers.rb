# frozen_string_literal: true

module ActiveDataSource
  module Testing
    # RSpec custom matchers for ActiveDataSource resources and controllers.
    #
    # Include in your spec_helper:
    #   RSpec.configure do |config|
    #     config.include ActiveDataSource::Testing::Matchers
    #   end
    module Matchers
      # ---------------------------------------------------------------------------
      # be_filterable_by(:field)
      # ---------------------------------------------------------------------------

      # @example
      #   expect(UserResource).to be_filterable_by(:status)
      #   expect(UserResource).to be_filterable_by(:status).with_operator(:eq)
      def be_filterable_by(field)
        FilterableMatcher.new(field)
      end

      class FilterableMatcher
        def initialize(field)
          @field    = field.to_sym
          @operator = nil
        end

        def with_operator(op)
          @operator = op.to_sym
          self
        end

        def matches?(resource_class)
          @resource = resource_class
          return false unless resource_class.filter_allowed?(@field)
          return true if @operator.nil?

          config = resource_class.filterable_config_for(@field)
          config.nil? || config[:operators].nil? || config[:operators].include?(@operator)
        end

        def failure_message
          "expected #{@resource.name} to be filterable by :#{@field}" +
            (@operator ? " with operator :#{@operator}" : "")
        end

        def failure_message_when_negated
          "expected #{@resource.name} not to be filterable by :#{@field}" +
            (@operator ? " with operator :#{@operator}" : "")
        end

        def description
          "be filterable by :#{@field}" + (@operator ? " with operator :#{@operator}" : "")
        end
      end

      # ---------------------------------------------------------------------------
      # be_sortable_by(:field)
      # ---------------------------------------------------------------------------

      # @example
      #   expect(UserResource).to be_sortable_by(:name)
      def be_sortable_by(field)
        SortableMatcher.new(field)
      end

      class SortableMatcher
        def initialize(field)
          @field = field.to_sym
        end

        def matches?(resource_class)
          @resource = resource_class
          resource_class.sort_allowed?(@field)
        end

        def failure_message
          "expected #{@resource.name} to be sortable by :#{@field}"
        end

        def failure_message_when_negated
          "expected #{@resource.name} not to be sortable by :#{@field}"
        end

        def description
          "be sortable by :#{@field}"
        end
      end

      # ---------------------------------------------------------------------------
      # be_searchable
      # ---------------------------------------------------------------------------

      # @example
      #   expect(UserResource).to be_searchable
      def be_searchable
        SearchableMatcher.new
      end

      class SearchableMatcher
        def matches?(resource_class)
          @resource = resource_class
          resource_class.searchable?
        end

        def failure_message
          "expected #{@resource.name} to be searchable (call `searchable :field` in the resource)"
        end

        def failure_message_when_negated
          "expected #{@resource.name} not to be searchable"
        end

        def description
          "be searchable"
        end
      end

      # ---------------------------------------------------------------------------
      # allow_including(:association)
      # ---------------------------------------------------------------------------

      # @example
      #   expect(UserResource).to allow_including(:organization)
      def allow_including(association)
        IncludableMatcher.new(association)
      end

      class IncludableMatcher
        def initialize(assoc)
          @assoc = assoc.to_sym
        end

        def matches?(resource_class)
          @resource = resource_class
          resource_class.include_allowed?(@assoc)
        end

        def failure_message
          "expected #{@resource.name} to allow including :#{@assoc}"
        end

        def failure_message_when_negated
          "expected #{@resource.name} not to allow including :#{@assoc}"
        end

        def description
          "allow including :#{@assoc}"
        end
      end

      # ---------------------------------------------------------------------------
      # respond_with_meta(:key)
      # ---------------------------------------------------------------------------

      # @example
      #   expect(response_hash).to respond_with_meta(:page)
      def respond_with_meta(key)
        MetaMatcher.new(key)
      end

      class MetaMatcher
        def initialize(key)
          @key = key.to_s
        end

        def matches?(response_hash)
          @response = response_hash
          response_hash.is_a?(Hash) &&
            response_hash.key?("meta") &&
            response_hash["meta"].key?(@key)
        end

        def failure_message
          "expected response to have meta.#{@key}"
        end

        def failure_message_when_negated
          "expected response not to have meta.#{@key}"
        end

        def description
          "respond with meta :#{@key}"
        end
      end

      # ---------------------------------------------------------------------------
      # have_ads_data
      # ---------------------------------------------------------------------------

      # @example
      #   expect(response_hash).to have_ads_data
      def have_ads_data
        AdsDataMatcher.new
      end

      class AdsDataMatcher
        def matches?(response_hash)
          @response = response_hash
          response_hash.is_a?(Hash) && response_hash.key?("data")
        end

        def failure_message
          "expected response to have a 'data' key"
        end

        def failure_message_when_negated
          "expected response not to have a 'data' key"
        end

        def description
          "have ads data"
        end
      end
    end
  end
end
