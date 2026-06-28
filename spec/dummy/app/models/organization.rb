# frozen_string_literal: true

# == Schema Information
# Table name: organizations
#   id         :integer  not null, primary key
#   name       :string   not null
#   code       :string   not null (tenant identifier)
#   plan       :string   default("free")
#   created_at :datetime not null
#   updated_at :datetime not null

class Organization < ApplicationRecord
  validates :name, :code, presence: true
  validates :code, uniqueness: true

  has_many :users, dependent: :destroy
  has_many :projects, dependent: :destroy
  has_many :tasks, through: :projects
end
