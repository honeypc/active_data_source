# frozen_string_literal: true

module ActiveDataSource
  module Query
    # Operators is the central registry of all supported filter operators.
    # Each operator has a canonical name (Symbol), aliases, and an SQL template.
    # Adapters (e.g. Ransack) map these canonical names to their own predicates.
    module Operators
      # Canonical operator definitions.
      # Keys are canonical operator symbols.
      # Values: { aliases:, sql_template:, value_cast: }
      DEFINITIONS = {
        # Equality
        eq:          { aliases: %w[equal equals is],            sql_template: "%s = ?"          },
        neq:         { aliases: %w[not_eq not_equal ne],        sql_template: "%s != ?"         },

        # Comparison
        gt:          { aliases: %w[greater_than above],         sql_template: "%s > ?"          },
        gte:         { aliases: %w[gte gteq greater_or_equal],  sql_template: "%s >= ?"         },
        lt:          { aliases: %w[less_than below],            sql_template: "%s < ?"          },
        lte:         { aliases: %w[lte lteq less_or_equal],     sql_template: "%s <= ?"         },

        # String matching
        contains:    { aliases: %w[cont include includes like], sql_template: "%s LIKE ?"       },
        starts_with: { aliases: %w[start begins prefix],        sql_template: "%s LIKE ?"       },
        ends_with:   { aliases: %w[end suffix],                 sql_template: "%s LIKE ?"       },
        matches:     { aliases: %w[match regex ilike],          sql_template: "%s ILIKE ?"      },

        # Set membership
        in:          { aliases: %w[any one_of],                 sql_template: "%s IN (?)"       },
        not_in:      { aliases: %w[not_any none_of],            sql_template: "%s NOT IN (?)"   },

        # Range
        between:     { aliases: %w[range],                      sql_template: "%s BETWEEN ? AND ?" },

        # Null checks
        null:        { aliases: %w[is_null nil blank_id],        sql_template: "%s IS NULL"      },
        not_null:    { aliases: %w[is_not_null present_id],      sql_template: "%s IS NOT NULL"  },

        # Presence (string blank check)
        blank:       { aliases: %w[empty is_blank],              sql_template: nil               }, # custom
        present:     { aliases: %w[not_blank is_present],        sql_template: nil               }, # custom

        # Boolean convenience
        true:        { aliases: %w[is_true yes on],              sql_template: "%s = TRUE"       },
        false:       { aliases: %w[is_false no off],             sql_template: "%s = FALSE"      },

        # Date/time helpers (relative)
        today:       { aliases: %w[this_day],                    sql_template: nil               },
        yesterday:   { aliases: [],                              sql_template: nil               },
        this_week:   { aliases: %w[current_week],                sql_template: nil               },
        last_week:   { aliases: %w[previous_week],               sql_template: nil               },
        this_month:  { aliases: %w[current_month],               sql_template: nil               },
        last_month:  { aliases: %w[previous_month],              sql_template: nil               },
        this_year:   { aliases: %w[current_year],                sql_template: nil               },
        last_year:   { aliases: %w[previous_year],               sql_template: nil               },

        # Explicit date/time
        date:        { aliases: %w[on_date],                     sql_template: "DATE(%s) = ?"   },
        time:        { aliases: %w[at_time],                     sql_template: "%s = ?"          },

        # Custom scope (value is the scope name)
        scope:       { aliases: %w[custom named],                sql_template: nil               }
      }.freeze

      # Build a reverse lookup: alias → canonical symbol
      ALIAS_MAP = DEFINITIONS.each_with_object({}) do |(canonical, config), map|
        map[canonical.to_s] = canonical
        config[:aliases].each { |a| map[a] = canonical }
      end.freeze

      # Resolve an operator string (possibly an alias) to its canonical Symbol.
      #
      # @param raw [String, Symbol]
      # @return [Symbol] canonical operator
      # @raise [ActiveDataSource::Errors::Base] if unknown
      def self.resolve(raw)
        canonical = ALIAS_MAP[raw.to_s.downcase]
        raise Errors::Base, "Unknown filter operator: #{raw.inspect}" unless canonical

        canonical
      end

      # Returns true if the operator is a relative date helper.
      #
      # @param operator [Symbol]
      # @return [Boolean]
      def self.relative_date?(operator)
        %i[today yesterday this_week last_week this_month last_month this_year last_year].include?(operator)
      end

      # Returns the date range for a relative date operator.
      #
      # @param operator [Symbol]
      # @return [Range<Date>]
      def self.date_range_for(operator)
        today = Date.current
        case operator
        when :today      then today..today
        when :yesterday  then (today - 1)..(today - 1)
        when :this_week  then today.beginning_of_week..today.end_of_week
        when :last_week  then (today - 1.week).beginning_of_week..(today - 1.week).end_of_week
        when :this_month then today.beginning_of_month..today.end_of_month
        when :last_month then (today - 1.month).beginning_of_month..(today - 1.month).end_of_month
        when :this_year  then today.beginning_of_year..today.end_of_year
        when :last_year  then (today - 1.year).beginning_of_year..(today - 1.year).end_of_year
        end
      end

      # Returns true if the operator requires no value (e.g. null, not_null, today).
      #
      # @param operator [Symbol]
      # @return [Boolean]
      def self.valueless?(operator)
        %i[null not_null blank present true false today yesterday
           this_week last_week this_month last_month this_year last_year].include?(operator)
      end

      # Returns all canonical operator names.
      #
      # @return [Array<Symbol>]
      def self.all
        DEFINITIONS.keys
      end
    end
  end
end
