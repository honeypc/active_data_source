# frozen_string_literal: true

module ActiveDataSource
  module Adapters
    # Kaminari pagination adapter.
    # Requires the `kaminari` gem.
    module Kaminari
      class << self
        # Paginate a scope with Kaminari.
        #
        # @param scope    [ActiveRecord::Relation]
        # @param page     [Integer]
        # @param per_page [Integer]
        # @return [Hash] { records: ActiveRecord::Relation, meta: Hash }
        def paginate(scope, page:, per_page:)
          require "kaminari"

          paged   = scope.page(page).per(per_page)
          total   = paged.total_count
          pages   = paged.total_pages

          {
            records: paged,
            meta: {
              page:      paged.current_page,
              per_page:  paged.limit_value,
              total:     total,
              pages:     pages,
              prev:      paged.prev_page,
              next:      paged.next_page
            }
          }
        end
      end
    end
  end
end
