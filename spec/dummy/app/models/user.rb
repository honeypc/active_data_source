# frozen_string_literal: true

# == Schema Information
# Table name: users
#   id              :integer  not null, primary key
#   name            :string   not null
#   email           :string   not null
#   status          :string   default("active")
#   role            :string   default("member")
#   age             :integer
#   organization_id :integer
#   created_at      :datetime not null
#   updated_at      :datetime not null

class User < ApplicationRecord
  acts_as_tenant :organization, optional: true
  rolify

  belongs_to :organization, optional: true
  has_many   :project_assignments, foreign_key: :assignee_id, dependent: :destroy
  has_many   :projects, through: :project_assignments
  has_many   :tasks,    through: :projects

  enum :status, { active: "active", inactive: "inactive", pending: "pending" }, default: "active"
  enum :role,   { member: "member", manager: "manager", admin: "admin" },       default: "member"

  validates :name, :email, presence: true
  validates :email, uniqueness: true, format: { with: URI::MailTo::EMAIL_REGEXP }

  scope :active,   -> { where(status: "active") }
  scope :admins,   -> { where(role: "admin") }

  def display_name
    "#{name} <#{email}>"
  end
end
