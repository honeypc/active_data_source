# frozen_string_literal: true

module ActiveDataSource
  module Adapters
    # Pagy pagination adapter.
    # Requires the `pagy` gem.
    module Pagy
      class << self
        # Paginate a scope with Pagy.
        #
        # @param scope    [ActiveRecord::Relation]
        # @param page     [Integer]
        # @param per_page [Integer]
        # @return [Hash] { records: Array, meta: Hash }
        def paginate(scope, page:, per_page:)
          require "pagy"
          require "pagy/extras/array"
          require "pagy/extras/metadata"

          # Pagy works with a controller, but here we use the backend-only API
          pagy_instance = ::Pagy.new(count: scope.count(:all), page: page, items: per_page)
          records = scope.offset(pagy_instance.offset).limit(pagy_instance.items)

          {
            records: records,
            meta: {
              page:     pagy_instance.page,
              per_page: pagy_instance.items,
              total:    pagy_instance.count,
              pages:    pagy_instance.pages,
              from:     pagy_instance.from,
              to:       pagy_instance.to,
              prev:     pagy_instance.prev,
              next:     pagy_instance.next
            }
          }
        rescue ::Pagy::OverflowError
          { records: scope.none, meta: { page: page, per_page: per_page, total: 0, pages: 0 } }
        end
      end
    end
  end
end
