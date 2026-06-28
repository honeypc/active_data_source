# frozen_string_literal: true

# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record.

ActiveRecord::Schema[8.0].define(version: 20_260_101_000_000) do
  create_table "organizations", force: :cascade do |t|
    t.string "name",       null: false
    t.string "code",       null: false
    t.string "plan",       null: false, default: "free"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["code"], name: "index_organizations_on_code", unique: true
  end

  create_table "users", force: :cascade do |t|
    t.string   "name",            null: false
    t.string   "email",           null: false
    t.string   "status",          null: false, default: "active"
    t.string   "role",            null: false, default: "member"
    t.integer  "age"
    t.integer  "organization_id"
    t.datetime "created_at",      null: false
    t.datetime "updated_at",      null: false
    t.index ["email"],           name: "index_users_on_email", unique: true
    t.index ["organization_id"], name: "index_users_on_organization_id"
  end

  create_table "projects", force: :cascade do |t|
    t.string   "name",            null: false
    t.string   "status",          null: false, default: "active"
    t.integer  "organization_id", null: false
    t.datetime "created_at",      null: false
    t.datetime "updated_at",      null: false
    t.index ["organization_id"], name: "index_projects_on_organization_id"
  end

  create_table "project_assignments", force: :cascade do |t|
    t.integer  "project_id",  null: false
    t.integer  "assignee_id", null: false
    t.datetime "created_at",  null: false
    t.datetime "updated_at",  null: false
  end

  create_table "tasks", force: :cascade do |t|
    t.string   "title",           null: false
    t.string   "status",          null: false, default: "todo"
    t.string   "priority",        null: false, default: "medium"
    t.integer  "project_id",      null: false
    t.integer  "assignee_id"
    t.integer  "organization_id"
    t.datetime "created_at",      null: false
    t.datetime "updated_at",      null: false
  end

  create_table "roles", force: :cascade do |t|
    t.string   "name"
    t.string   "resource_type"
    t.integer  "resource_id"
    t.datetime "created_at",    null: false
    t.datetime "updated_at",    null: false
    t.index ["name", "resource_type", "resource_id"], name: "index_roles_on_name_and_resource_type_and_resource_id"
  end

  create_table "users_roles", id: false do |t|
    t.integer "user_id"
    t.integer "role_id"
    t.index ["user_id", "role_id"], name: "index_users_roles_on_user_id_and_role_id"
  end
end
