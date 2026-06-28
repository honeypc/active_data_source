# frozen_string_literal: true

class CreateDemoSchema < ActiveRecord::Migration[8.0]
  def change
    create_table :organizations do |t|
      t.string :name,  null: false
      t.string :code,  null: false
      t.string :plan,  null: false, default: "free"
      t.timestamps
    end
    add_index :organizations, :code, unique: true

    create_table :users do |t|
      t.string  :name,            null: false
      t.string  :email,           null: false
      t.string  :status,          null: false, default: "active"
      t.string  :role,            null: false, default: "member"
      t.integer :age
      t.integer :organization_id, index: true
      t.timestamps
    end
    add_index :users, :email, unique: true

    create_table :projects do |t|
      t.string  :name,            null: false
      t.string  :status,          null: false, default: "active"
      t.integer :organization_id, null: false, index: true
      t.timestamps
    end

    create_table :project_assignments do |t|
      t.integer :project_id,  null: false, index: true
      t.integer :assignee_id, null: false, index: true
      t.timestamps
    end

    create_table :tasks do |t|
      t.string  :title,           null: false
      t.string  :status,          null: false, default: "todo"
      t.string  :priority,        null: false, default: "medium"
      t.integer :project_id,      null: false, index: true
      t.integer :assignee_id,     index: true
      t.integer :organization_id, index: true
      t.timestamps
    end

    # Rolify tables
    create_table :roles do |t|
      t.string   :name
      t.string   :resource_type
      t.integer  :resource_id
      t.timestamps
    end
    add_index :roles, [:name, :resource_type, :resource_id]

    create_table :users_roles, id: false do |t|
      t.integer :user_id
      t.integer :role_id
    end
    add_index :users_roles, [:user_id, :role_id]
  end
end
