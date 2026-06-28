# frozen_string_literal: true

# Demo seed data for the active_data_source dummy app

puts "Seeding demo data..."

# Organizations
acme    = Organization.find_or_create_by!(code: "acme")    { |o| o.name = "ACME Corp";  o.plan = "pro" }
startup = Organization.find_or_create_by!(code: "startup") { |o| o.name = "StartupCo"; o.plan = "free" }
bigco   = Organization.find_or_create_by!(code: "bigco")   { |o| o.name = "BigCo Inc"; o.plan = "enterprise" }

# Admin user
alice = User.find_or_create_by!(email: "alice@acme.com") do |u|
  u.name            = "Alice Johnson"
  u.status          = "active"
  u.role            = "admin"
  u.age             = 32
  u.organization_id = acme.id
end

# Manager user
User.find_or_create_by!(email: "bob@acme.com") do |u|
  u.name            = "Bob Smith"
  u.status          = "active"
  u.role            = "manager"
  u.age             = 28
  u.organization_id = acme.id
end

# Member user
User.find_or_create_by!(email: "charlie@startup.com") do |u|
  u.name            = "Charlie Brown"
  u.status          = "active"
  u.role            = "member"
  u.age             = 25
  u.organization_id = startup.id
end

# BigCo admin
User.find_or_create_by!(email: "diana@bigco.com") do |u|
  u.name            = "Diana Prince"
  u.status          = "active"
  u.role            = "admin"
  u.age             = 35
  u.organization_id = bigco.id
end

# Random users
20.times do |i|
  org = [acme, startup, bigco].sample
  User.find_or_create_by!(email: "user#{i + 5}@#{org.code}.com") do |u|
    u.name            = "Demo User #{i + 5}"
    u.status          = %w[active inactive pending].sample
    u.role            = %w[member manager admin].sample
    u.age             = rand(22..55)
    u.organization_id = org.id
  end
end

# Projects
alpha = Project.find_or_create_by!(name: "Alpha", organization_id: acme.id) { |p| p.status = "active" }
Project.find_or_create_by!(name: "Beta", organization_id: acme.id) { |p| p.status = "completed" }

# Tasks
Task.find_or_create_by!(title: "Design database schema", project_id: alpha.id) do |t|
  t.status          = "done"
  t.priority        = "high"
  t.organization_id = acme.id
end

Task.find_or_create_by!(title: "Build API", project_id: alpha.id) do |t|
  t.status          = "in_progress"
  t.priority        = "critical"
  t.assignee_id     = alice.id
  t.organization_id = acme.id
end

Task.find_or_create_by!(title: "Write tests", project_id: alpha.id) do |t|
  t.status          = "todo"
  t.priority        = "medium"
  t.organization_id = acme.id
end

puts "Seed complete: #{Organization.count} orgs, #{User.count} users, #{Project.count} projects, #{Task.count} tasks"
