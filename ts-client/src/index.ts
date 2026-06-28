/**
 * @active-data-source/client
 *
 * TypeScript client for the active_data_source Rails gem.
 *
 * @example
 * import { DataSource, QueryBuilder } from "@active-data-source/client";
 *
 * const users = new DataSource("/users");
 *
 * const result = await users
 *   .eq("status", "active")
 *   .contains("name", "john")
 *   .sort("created_at", "desc")
 *   .page(2)
 *   .per(25)
 *   .fetch();
 *
 * console.log(result.data);   // Array of user records
 * console.log(result.meta);   // { page: 2, per_page: 25, total: 150, pages: 6 }
 */

export { DataSource } from "./DataSource";
export { QueryBuilder } from "./QueryBuilder";
export type {
  AdsResponse,
  AdsRecordResponse,
  AdsMeta,
  AdsLinks,
  AdsError,
  AdsSchema,
  AdsFieldSchema,
  AdsRelationSchema,
  FilterOperator,
  FilterCondition,
  SortDirective,
  QueryState,
  DataSourceOptions,
} from "./types";
