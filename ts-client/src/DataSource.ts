import { QueryBuilder } from "./QueryBuilder";
import type {
  AdsResponse,
  AdsRecordResponse,
  AdsSchema,
  AdsError,
  DataSourceOptions,
} from "./types";

/**
 * DataSource — the primary API for fetching data from an ActiveDataSource Rails endpoint.
 *
 * @example
 * const users = new DataSource("/users");
 * const result = await users
 *   .eq("status", "active")
 *   .contains("name", "john")
 *   .sort("created_at", "desc")
 *   .page(2)
 *   .per(25)
 *   .fetch();
 *
 * console.log(result.data);   // Array of records
 * console.log(result.meta);   // { page, per_page, total, pages }
 */
export class DataSource<T = Record<string, unknown>> {
  private readonly endpoint: string;
  private readonly options: DataSourceOptions;
  private readonly builder: QueryBuilder;

  constructor(endpoint: string, options: DataSourceOptions = {}) {
    this.endpoint = endpoint.replace(/\/$/, "");
    this.options = options;
    this.builder = new QueryBuilder();
  }

  // ---------------------------------------------------------------------------
  // Fluent filter methods — delegate to QueryBuilder, return new DataSource
  // ---------------------------------------------------------------------------

  eq(field: string, value: unknown): DataSource<T> {
    return this.clone(this.builder.eq(field, value));
  }

  neq(field: string, value: unknown): DataSource<T> {
    return this.clone(this.builder.neq(field, value));
  }

  contains(field: string, value: string): DataSource<T> {
    return this.clone(this.builder.contains(field, value));
  }

  startsWith(field: string, value: string): DataSource<T> {
    return this.clone(this.builder.startsWith(field, value));
  }

  endsWith(field: string, value: string): DataSource<T> {
    return this.clone(this.builder.endsWith(field, value));
  }

  gt(field: string, value: number | string): DataSource<T> {
    return this.clone(this.builder.gt(field, value));
  }

  gte(field: string, value: number | string): DataSource<T> {
    return this.clone(this.builder.gte(field, value));
  }

  lt(field: string, value: number | string): DataSource<T> {
    return this.clone(this.builder.lt(field, value));
  }

  lte(field: string, value: number | string): DataSource<T> {
    return this.clone(this.builder.lte(field, value));
  }

  in(field: string, values: unknown[]): DataSource<T> {
    return this.clone(this.builder.in(field, values));
  }

  notIn(field: string, values: unknown[]): DataSource<T> {
    return this.clone(this.builder.notIn(field, values));
  }

  between(field: string, min: unknown, max: unknown): DataSource<T> {
    return this.clone(this.builder.between(field, min, max));
  }

  isNull(field: string): DataSource<T> {
    return this.clone(this.builder.isNull(field));
  }

  isNotNull(field: string): DataSource<T> {
    return this.clone(this.builder.isNotNull(field));
  }

  sort(field: string, direction: "asc" | "desc" = "asc"): DataSource<T> {
    return this.clone(this.builder.sort(field, direction));
  }

  search(term: string): DataSource<T> {
    return this.clone(this.builder.search(term));
  }

  include(...associations: string[]): DataSource<T> {
    return this.clone(this.builder.include(...associations));
  }

  fields(...fieldNames: string[]): DataSource<T> {
    return this.clone(this.builder.fields(...fieldNames));
  }

  page(n: number): DataSource<T> {
    return this.clone(this.builder.page(n));
  }

  per(n: number): DataSource<T> {
    return this.clone(this.builder.per(n));
  }

  groupBy(...fields: string[]): DataSource<T> {
    return this.clone(this.builder.groupBy(...fields));
  }

  aggregate(...aggs: string[]): DataSource<T> {
    return this.clone(this.builder.aggregate(...aggs));
  }

  // ---------------------------------------------------------------------------
  // Fetch methods
  // ---------------------------------------------------------------------------

  /**
   * Fetch a paginated collection.
   *
   * @returns AdsResponse<T>
   */
  async fetch(): Promise<AdsResponse<T>> {
    const url = this.buildUrl(this.endpoint);
    const response = await this.request<AdsResponse<T>>(url, "GET");
    return this.applyTransform(response);
  }

  /**
   * Fetch a single record by ID.
   *
   * @param id Record ID
   */
  async find(id: string | number): Promise<AdsRecordResponse<T>> {
    const url = this.buildUrl(`${this.endpoint}/${id}`);
    return this.request<AdsRecordResponse<T>>(url, "GET");
  }

  /**
   * Create a new record.
   *
   * @param data Record attributes
   */
  async create(data: Partial<T>): Promise<AdsRecordResponse<T>> {
    const url = this.buildUrl(this.endpoint);
    return this.request<AdsRecordResponse<T>>(url, "POST", data);
  }

  /**
   * Update an existing record.
   *
   * @param id   Record ID
   * @param data Updated attributes
   */
  async update(id: string | number, data: Partial<T>): Promise<AdsRecordResponse<T>> {
    const url = this.buildUrl(`${this.endpoint}/${id}`);
    return this.request<AdsRecordResponse<T>>(url, "PATCH", data);
  }

  /**
   * Delete a record.
   *
   * @param id Record ID
   */
  async destroy(id: string | number): Promise<void> {
    const url = this.buildUrl(`${this.endpoint}/${id}`);
    await this.rawRequest(url, "DELETE");
  }

  /**
   * Fetch the schema endpoint.
   */
  async schema(): Promise<AdsSchema> {
    const url = this.buildUrl(`${this.endpoint}/schema`);
    return this.request<AdsSchema>(url, "GET");
  }

  /**
   * Fetch statistics.
   */
  async statistics(): Promise<{ data: Record<string, unknown>; errors: AdsError[] }> {
    const url = this.buildUrl(`${this.endpoint}/statistics`);
    return this.request(url, "GET");
  }

  // ---------------------------------------------------------------------------
  // Private helpers
  // ---------------------------------------------------------------------------

  private buildUrl(base: string): string {
    const qs = this.builder.toQueryString();
    const baseUrl = this.options.baseUrl ? `${this.options.baseUrl}${base}` : base;
    return qs ? `${baseUrl}?${qs}` : baseUrl;
  }

  private async request<R>(url: string, method: string, body?: unknown): Promise<R> {
    const response = await this.rawRequest(url, method, body);
    const json = await response.json() as R;

    // Call error handler if configured
    if (this.options.onError && "errors" in (json as object)) {
      const errors = (json as { errors?: AdsError[] }).errors ?? [];
      if (errors.length > 0) this.options.onError(errors);
    }

    return json;
  }

  private async rawRequest(url: string, method: string, body?: unknown): Promise<Response> {
    const headers: Record<string, string> = {
      "Content-Type": "application/json",
      Accept: "application/json",
      ...this.options.headers,
    };

    // Attach CSRF token if configured
    const csrf = typeof this.options.csrfToken === "function"
      ? this.options.csrfToken()
      : this.options.csrfToken;
    if (csrf) headers["X-CSRF-Token"] = csrf;

    const init: RequestInit = {
      method,
      headers,
      credentials: this.options.credentials ?? "same-origin",
    };

    if (body !== undefined) {
      init.body = JSON.stringify(body);
    }

    const response = await fetch(url, init);

    if (!response.ok && response.status !== 422) {
      throw new Error(`ActiveDataSource request failed: ${response.status} ${response.statusText}`);
    }

    return response;
  }

  private applyTransform(response: AdsResponse<T>): AdsResponse<T> {
    if (this.options.transform) {
      return { ...response, data: this.options.transform(response.data) };
    }
    return response;
  }

  /** Create a new DataSource with an updated builder. */
  private clone(newBuilder: QueryBuilder): DataSource<T> {
    const ds = new DataSource<T>(this.endpoint, this.options);
    (ds as unknown as { builder: QueryBuilder }).builder = newBuilder;
    return ds;
  }
}
