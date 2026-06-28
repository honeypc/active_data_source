import type {
  FilterOperator,
  FilterCondition,
  SortDirective,
  QueryState,
} from "./types";

/**
 * Immutable fluent query builder.
 *
 * Each method returns a new QueryBuilder instance — the original is never mutated.
 *
 * @example
 * const qb = new QueryBuilder()
 *   .eq("status", "active")
 *   .contains("name", "john")
 *   .sort("created_at", "desc")
 *   .page(2)
 *   .per(25);
 *
 * const params = qb.toParams();
 */
export class QueryBuilder {
  private readonly state: Readonly<QueryState>;

  constructor(state?: Partial<QueryState>) {
    this.state = Object.freeze({
      filters: [],
      sorts: [],
      search: undefined,
      includes: [],
      fields: [],
      groups: [],
      aggregates: [],
      page: 1,
      per_page: 25,
      cursor: undefined,
      ...state,
    });
  }

  // ---------------------------------------------------------------------------
  // Filter methods
  // ---------------------------------------------------------------------------

  /**
   * Add a filter with a specific operator.
   */
  filter(field: string, operator: FilterOperator, value?: unknown): QueryBuilder {
    return this.withState({
      filters: [
        ...this.state.filters,
        { field, operator, value } as FilterCondition,
      ],
    });
  }

  /** Filter: field equals value */
  eq(field: string, value: unknown): QueryBuilder {
    return this.filter(field, "eq", value);
  }

  /** Filter: field does not equal value */
  neq(field: string, value: unknown): QueryBuilder {
    return this.filter(field, "neq", value);
  }

  /** Filter: field contains string */
  contains(field: string, value: string): QueryBuilder {
    return this.filter(field, "contains", value);
  }

  /** Filter: field starts with string */
  startsWith(field: string, value: string): QueryBuilder {
    return this.filter(field, "starts_with", value);
  }

  /** Filter: field ends with string */
  endsWith(field: string, value: string): QueryBuilder {
    return this.filter(field, "ends_with", value);
  }

  /** Filter: field > value */
  gt(field: string, value: number | string): QueryBuilder {
    return this.filter(field, "gt", value);
  }

  /** Filter: field >= value */
  gte(field: string, value: number | string): QueryBuilder {
    return this.filter(field, "gte", value);
  }

  /** Filter: field < value */
  lt(field: string, value: number | string): QueryBuilder {
    return this.filter(field, "lt", value);
  }

  /** Filter: field <= value */
  lte(field: string, value: number | string): QueryBuilder {
    return this.filter(field, "lte", value);
  }

  /** Filter: field IN array */
  in(field: string, values: unknown[]): QueryBuilder {
    return this.filter(field, "in", values);
  }

  /** Filter: field NOT IN array */
  notIn(field: string, values: unknown[]): QueryBuilder {
    return this.filter(field, "not_in", values);
  }

  /** Filter: field BETWEEN [min, max] */
  between(field: string, min: unknown, max: unknown): QueryBuilder {
    return this.filter(field, "between", [min, max]);
  }

  /** Filter: field IS NULL */
  isNull(field: string): QueryBuilder {
    return this.filter(field, "null");
  }

  /** Filter: field IS NOT NULL */
  isNotNull(field: string): QueryBuilder {
    return this.filter(field, "not_null");
  }

  /** Filter: field is true */
  isTrue(field: string): QueryBuilder {
    return this.filter(field, "true");
  }

  /** Filter: field is false */
  isFalse(field: string): QueryBuilder {
    return this.filter(field, "false");
  }

  /** Filter: field = today */
  today(field: string): QueryBuilder {
    return this.filter(field, "today");
  }

  /** Filter: field within this week */
  thisWeek(field: string): QueryBuilder {
    return this.filter(field, "this_week");
  }

  /** Filter: field within this month */
  thisMonth(field: string): QueryBuilder {
    return this.filter(field, "this_month");
  }

  // ---------------------------------------------------------------------------
  // Sort methods
  // ---------------------------------------------------------------------------

  /**
   * Add a sort directive.
   *
   * @example
   *   qb.sort("created_at", "desc").sort("name", "asc")
   */
  sort(field: string, direction: "asc" | "desc" = "asc"): QueryBuilder {
    return this.withState({
      sorts: [...this.state.sorts, { field, direction } as SortDirective],
    });
  }

  // ---------------------------------------------------------------------------
  // Search
  // ---------------------------------------------------------------------------

  /**
   * Set the full-text search term.
   */
  search(term: string): QueryBuilder {
    return this.withState({ search: term });
  }

  // ---------------------------------------------------------------------------
  // Includes
  // ---------------------------------------------------------------------------

  /**
   * Request sideloaded associations.
   *
   * @example
   *   qb.include("organization", "roles")
   */
  include(...associations: string[]): QueryBuilder {
    return this.withState({
      includes: [...(this.state.includes ?? []), ...associations],
    });
  }

  // ---------------------------------------------------------------------------
  // Fields (sparse fieldsets)
  // ---------------------------------------------------------------------------

  /**
   * Select specific fields (sparse fieldsets).
   */
  fields(...fieldNames: string[]): QueryBuilder {
    return this.withState({ fields: fieldNames });
  }

  // ---------------------------------------------------------------------------
  // Pagination
  // ---------------------------------------------------------------------------

  /**
   * Set the page number.
   */
  page(n: number): QueryBuilder {
    return this.withState({ page: Math.max(1, n) });
  }

  /**
   * Set the number of records per page.
   */
  per(n: number): QueryBuilder {
    return this.withState({ per_page: Math.max(1, n) });
  }

  /**
   * Set a cursor for cursor-based pagination.
   */
  cursor(cursor: string): QueryBuilder {
    return this.withState({ cursor });
  }

  // ---------------------------------------------------------------------------
  // Grouping & Aggregates
  // ---------------------------------------------------------------------------

  /** Group by fields */
  groupBy(...fields: string[]): QueryBuilder {
    return this.withState({ groups: fields });
  }

  /** Request aggregate functions */
  aggregate(...aggs: string[]): QueryBuilder {
    return this.withState({ aggregates: aggs });
  }

  // ---------------------------------------------------------------------------
  // Serialization
  // ---------------------------------------------------------------------------

  /**
   * Convert current state to a flat URL params object.
   */
  toParams(): Record<string, string | undefined> {
    const params: Record<string, string | undefined> = {};

    // Filters → filter[field][op]=value
    for (const f of this.state.filters) {
      const value = Array.isArray(f.value)
        ? (f.value as unknown[]).join(",")
        : f.value !== undefined
        ? String(f.value)
        : undefined;
      params[`filter[${f.field}][${f.operator}]`] = value;
    }

    // Sorts → sort=-created_at,name
    if (this.state.sorts.length > 0) {
      params["sort"] = this.state.sorts
        .map((s) => (s.direction === "desc" ? `-${s.field}` : s.field))
        .join(",");
    }

    if (this.state.search) params["search"] = this.state.search;
    if (this.state.includes?.length) params["include"] = this.state.includes.join(",");
    if (this.state.fields?.length) params["fields"] = this.state.fields.join(",");
    if (this.state.groups?.length) params["group"] = this.state.groups.join(",");
    if (this.state.aggregates?.length) params["aggregate"] = this.state.aggregates.join(",");

    params["page"] = String(this.state.page);
    params["per_page"] = String(this.state.per_page);

    if (this.state.cursor) params["cursor"] = this.state.cursor;

    return params;
  }

  /**
   * Convert current state to a URLSearchParams object.
   */
  toSearchParams(): URLSearchParams {
    const raw = this.toParams();
    const sp = new URLSearchParams();
    for (const [k, v] of Object.entries(raw)) {
      if (v !== undefined) sp.set(k, v);
    }
    return sp;
  }

  /**
   * Build a full query string (without leading `?`).
   */
  toQueryString(): string {
    return this.toSearchParams().toString();
  }

  /**
   * Clone the builder, merging new state.
   */
  private withState(partial: Partial<QueryState>): QueryBuilder {
    return new QueryBuilder({ ...this.state, ...partial });
  }

  /** Read-only access to current state (for debugging). */
  get currentState(): Readonly<QueryState> {
    return this.state;
  }
}
