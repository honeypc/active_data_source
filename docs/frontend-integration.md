# Frontend Integration Guide

ActiveDataSource is frontend-agnostic. This guide shows integration patterns for major frontend frameworks.

---

## TypeScript / JavaScript Client

```bash
npm install @active-data-source/client
```

```typescript
import { DataSource } from "@active-data-source/client";

const users = new DataSource<User>("/users", {
  // Automatically read Rails CSRF token from meta tag
  csrfToken: () =>
    document.querySelector<HTMLMetaElement>('meta[name="csrf-token"]')?.content ?? "",
  // Called when the server returns errors
  onError: (errors) => console.error("ADS errors:", errors),
});

// Fluent filtering & pagination
const result = await users
  .eq("status", "active")
  .contains("name", "john")
  .gte("age", 18)
  .sort("created_at", "desc")
  .include("organization")
  .fields("id", "name", "email", "status")
  .page(2)
  .per(25)
  .fetch();

result.data;  // User[]
result.meta;  // { page, per_page, total, pages }
result.aggregates; // { count: 512 }
```

---

## Stimulus

```javascript
// app/javascript/controllers/users_table_controller.js
import { Controller } from "@hotwired/stimulus"
import { DataSource } from "@active-data-source/client"

export default class extends Controller {
  static targets = ["tbody", "total", "search"]
  static values  = { endpoint: String, page: Number, perPage: Number }

  connect() {
    this.source = new DataSource(this.endpointValue, {
      csrfToken: () => document.querySelector('meta[name="csrf-token"]').content,
    });
    this.pageValue    = 1;
    this.perPageValue = 25;
    this.load();
  }

  async load() {
    const result = await this.source
      .sort("created_at", "desc")
      .page(this.pageValue)
      .per(this.perPageValue)
      .fetch();

    this.renderRows(result.data);
    this.totalTarget.textContent = `${result.meta.total} records`;
  }

  async search() {
    const term = this.searchTarget.value;
    this.source = this.source.search(term).page(1);
    await this.load();
  }

  renderRows(users) {
    this.tbodyTarget.innerHTML = users.map(u => `
      <tr>
        <td>${u.id}</td>
        <td>${u.name}</td>
        <td>${u.email}</td>
        <td>${u.status}</td>
      </tr>
    `).join("");
  }
}
```

```html
<div data-controller="users-table"
     data-users-table-endpoint-value="/users">
  <input data-users-table-target="search"
         data-action="input->users-table#search"
         placeholder="Search users..." />
  <span data-users-table-target="total"></span>
  <table>
    <tbody data-users-table-target="tbody"></tbody>
  </table>
</div>
```

---

## React / TanStack Table

```tsx
import { useEffect, useState } from "react";
import { DataSource } from "@active-data-source/client";
import {
  useReactTable,
  getCoreRowModel,
  flexRender,
} from "@tanstack/react-table";

const source = new DataSource<User>("/users", {
  csrfToken: () => document.querySelector('meta[name="csrf-token"]')?.content ?? "",
});

export function UsersTable() {
  const [data, setData]     = useState<User[]>([]);
  const [meta, setMeta]     = useState({ total: 0, pages: 0, page: 1 });
  const [search, setSearch] = useState("");

  useEffect(() => {
    source
      .search(search)
      .sort("created_at", "desc")
      .page(meta.page)
      .per(25)
      .fetch()
      .then((res) => {
        setData(res.data);
        setMeta((m) => ({ ...m, ...res.meta }));
      });
  }, [search, meta.page]);

  const columns = [
    { accessorKey: "id",     header: "ID" },
    { accessorKey: "name",   header: "Name" },
    { accessorKey: "email",  header: "Email" },
    { accessorKey: "status", header: "Status" },
  ];

  const table = useReactTable({ data, columns, getCoreRowModel: getCoreRowModel() });

  return (
    <div>
      <input value={search} onChange={(e) => setSearch(e.target.value)} placeholder="Search..." />
      <table>
        <thead>
          {table.getHeaderGroups().map((hg) => (
            <tr key={hg.id}>
              {hg.headers.map((h) => (
                <th key={h.id}>{flexRender(h.column.columnDef.header, h.getContext())}</th>
              ))}
            </tr>
          ))}
        </thead>
        <tbody>
          {table.getRowModel().rows.map((row) => (
            <tr key={row.id}>
              {row.getVisibleCells().map((cell) => (
                <td key={cell.id}>{flexRender(cell.column.columnDef.cell, cell.getContext())}</td>
              ))}
            </tr>
          ))}
        </tbody>
      </table>
      <p>{meta.total} total records · Page {meta.page} of {meta.pages}</p>
    </div>
  );
}
```

---

## Vue 3 / Composition API

```vue
<script setup lang="ts">
import { ref, watch } from "vue";
import { DataSource } from "@active-data-source/client";

const source = new DataSource("/users", {
  csrfToken: () => document.querySelector<HTMLMetaElement>('meta[name="csrf-token"]')?.content ?? "",
});

const users  = ref([]);
const meta   = ref({ total: 0, pages: 0, page: 1, per_page: 25 });
const search = ref("");
const page   = ref(1);

async function load() {
  const result = await source
    .search(search.value)
    .sort("created_at", "desc")
    .page(page.value)
    .per(25)
    .fetch();
  users.value = result.data;
  meta.value  = result.meta;
}

watch([search, page], load, { immediate: true });
</script>

<template>
  <div>
    <input v-model="search" placeholder="Search..." />
    <table>
      <tr v-for="user in users" :key="user.id">
        <td>{{ user.name }}</td>
        <td>{{ user.email }}</td>
        <td>{{ user.status }}</td>
      </tr>
    </table>
    <button @click="page--" :disabled="page <= 1">Prev</button>
    <span>{{ meta.page }} / {{ meta.pages }}</span>
    <button @click="page++" :disabled="page >= meta.pages">Next</button>
  </div>
</template>
```

---

## Alpine.js

```html
<div x-data="usersTable()" x-init="load()">
  <input x-model="search" @input.debounce="load()" placeholder="Search...">
  <template x-for="user in users" :key="user.id">
    <div>
      <span x-text="user.name"></span>
      <span x-text="user.email"></span>
    </div>
  </template>
  <span x-text="`${meta.total} total`"></span>
</div>

<script type="module">
import { DataSource } from "@active-data-source/client";

window.usersTable = () => ({
  source: new DataSource("/users"),
  users: [],
  meta:  {},
  search: "",
  page: 1,

  async load() {
    const result = await this.source
      .search(this.search)
      .page(this.page)
      .per(25)
      .fetch();
    this.users = result.data;
    this.meta  = result.meta;
  }
});
</script>
```

---

## HTMX

HTMX works directly with Rails controller responses. No TypeScript client needed.

```html
<div id="users-table"
     hx-get="/users"
     hx-trigger="load, search-changed from:body"
     hx-target="#users-table"
     hx-include="#filter-form">
  <!-- rendered by Rails partial -->
</div>

<form id="filter-form">
  <input name="search" hx-trigger="input changed delay:300ms"
         hx-post="/search-changed" hx-target="#users-table" />
  <select name="filter[status][eq]">
    <option value="">All</option>
    <option value="active">Active</option>
  </select>
</form>
```

---

## Turbo Frames

```erb
<%# app/views/users/index.html.erb %>
<turbo-frame id="users-table" src="/users" loading="lazy">
  <table>
    <% @result.records.each do |user| %>
      <tr>
        <td><%= user.name %></td>
        <td><%= user.email %></td>
        <td><%= user.status %></td>
      </tr>
    <% end %>
  </table>
  <%= pagy_nav(@pagy) %>
</turbo-frame>
```
