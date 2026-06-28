/**
 * Type definitions for the ActiveDataSource TypeScript client.
 */

// ---------------------------------------------------------------------------
// Response envelope
// ---------------------------------------------------------------------------

export interface AdsResponse<T = unknown> {
  data: T[];
  meta: AdsMeta;
  links: AdsLinks;
  included: unknown[];
  aggregates: Record<string, number | null>;
  errors: AdsError[];
}

export interface AdsMeta {
  page: number;
  per_page: number;
  total: number;
  pages: number;
  from?: number;
  to?: number;
  prev?: number | null;
  next?: number | null;
  resource?: string;
}

export interface AdsLinks {
  self?: string;
  first?: string;
  prev?: string;
  next?: string;
  last?: string;
}

export interface AdsError {
  code?: string;
  message: string;
  field?: string;
  resource?: string;
}

// ---------------------------------------------------------------------------
// Single record response
// ---------------------------------------------------------------------------

export interface AdsRecordResponse<T = unknown> {
  data: T;
  errors: AdsError[];
}

// ---------------------------------------------------------------------------
// Schema
// ---------------------------------------------------------------------------

export interface AdsFieldSchema {
  name: string;
  type?: string;
  required?: boolean;
  default?: unknown;
  read_only?: boolean;
  write_only?: boolean;
  computed?: boolean;
  options?: string[];
  description?: string;
  placeholder?: string;
  hidden?: boolean;
  validations?: Record<string, unknown>;
}

export interface AdsRelationSchema {
  name: string;
  kind: "belongs_to" | "has_many" | "has_one";
  resource?: string;
  foreign_key?: string;
  optional?: boolean;
}

export interface AdsSchema {
  resource: string;
  model?: string;
  fields: AdsFieldSchema[];
  relations: AdsRelationSchema[];
  filterable: string[];
  sortable: string[];
  searchable: string[];
  includable: string[];
  allowed_filters: string[];
  allowed_sorts: string[];
  allowed_includes: string[];
  allowed_fields: string[];
  allowed_groups: string[];
  allowed_aggregates: string[];
  default_sort: { field?: string; direction?: "asc" | "desc" };
  pagination: { default_page_size: number; maximum_page_size: number };
  flags: {
    exportable: boolean;
    importable: boolean;
    cacheable: boolean;
    broadcastable: boolean;
    readonly: boolean;
  };
}

// ---------------------------------------------------------------------------
// Filter operators
// ---------------------------------------------------------------------------

export type FilterOperator =
  | "eq" | "neq"
  | "gt" | "gte" | "lt" | "lte"
  | "contains" | "starts_with" | "ends_with" | "matches"
  | "in" | "not_in"
  | "between"
  | "null" | "not_null"
  | "blank" | "present"
  | "true" | "false"
  | "today" | "yesterday"
  | "this_week" | "last_week"
  | "this_month" | "last_month"
  | "this_year" | "last_year"
  | "date" | "time"
  | "scope";

// ---------------------------------------------------------------------------
// Query builder types
// ---------------------------------------------------------------------------

export interface FilterCondition {
  field: string;
  operator: FilterOperator;
  value?: unknown;
}

export interface SortDirective {
  field: string;
  direction: "asc" | "desc";
}

export interface QueryState {
  filters: FilterCondition[];
  sorts: SortDirective[];
  search?: string;
  includes?: string[];
  fields?: string[];
  groups?: string[];
  aggregates?: string[];
  page: number;
  per_page: number;
  cursor?: string;
}

// ---------------------------------------------------------------------------
// Request options
// ---------------------------------------------------------------------------

export interface DataSourceOptions {
  baseUrl?: string;
  headers?: Record<string, string>;
  credentials?: RequestCredentials;
  csrfToken?: string | (() => string);
  onError?: (errors: AdsError[]) => void;
  transform?: <T>(data: T[]) => T[];
}
