# frozen_string_literal: true

acme = Organization.find_or_create_by!(name: "Acme Corp") do |org|
  org.slug = "acme-corp"
end

globex = Organization.find_or_create_by!(name: "Globex Inc") do |org|
  org.slug = "globex-inc"
 end

alice = User.unscoped.find_or_create_by!(email: "alice@acme.com") do |user|
  user.organization = acme
  user.name = "Alice Johnson"
  user.password = "Password1!"
  user.password_confirmation = "Password1!"
end

bob = User.unscoped.find_or_create_by!(email: "bob@acme.com") do |user|
  user.organization = acme
  user.name = "Bob Smith"
  user.password = "Password1!"
  user.password_confirmation = "Password1!"
end

carol = User.unscoped.find_or_create_by!(email: "carol@globex.com") do |user|
  user.organization = globex
  user.name = "Carol Williams"
  user.password = "Password1!"
  user.password_confirmation = "Password1!"
end

# Acme tasks
tasks_data = [
  { title: "Set up CI/CD pipeline", description: "Configure GitHub Actions for automated testing and deployment.", status: :in_progress, priority: :high, author: alice, assigned_to: bob },
  { title: "Design database schema", description: "Create ERD and finalize the PostgreSQL schema for v1.", status: :done, priority: :high, author: alice, assigned_to: alice },
  { title: "Write API documentation", description: "Document all REST endpoints with request/response examples.", status: :pending, priority: :medium, author: bob, assigned_to: alice },
  { title: "Implement rate limiting", description: "Add rate limiting middleware to prevent API abuse.", status: :pending, priority: :low, author: bob, assigned_to: nil },
  { title: "Fix login redirect bug", description: "Users are not redirected to dashboard after login on mobile.", status: :in_progress, priority: :high, author: alice, assigned_to: bob, due_date: Date.tomorrow },
  { title: "Add search feature", description: "Implement full-text search across tasks using ILIKE.", status: :pending, priority: :medium, author: alice, assigned_to: nil },
]

tasks_data.each do |attrs|
  Task.unscoped.find_or_create_by!(title: attrs[:title], organization: acme) do |task|
    task.description = attrs[:description]
    task.status = attrs[:status]
    task.priority = attrs[:priority]
    task.author = attrs[:author]
    task.assigned_to = attrs[:assigned_to]
    task.organization = acme
    task.due_date = attrs[:due_date]
  end
end

# Globex tasks
globex_tasks = [
  { title: "Migrate legacy data", description: "Write migration scripts for the legacy MySQL database.", status: :in_progress, priority: :high, author: carol, assigned_to: carol },
  { title: "Set up monitoring", description: "Configure Datadog dashboards and alerts.", status: :pending, priority: :medium, author: carol, assigned_to: nil },
]

globex_tasks.each do |attrs|
  Task.unscoped.find_or_create_by!(title: attrs[:title], organization: globex) do |task|
    task.description = attrs[:description]
    task.status = attrs[:status]
    task.priority = attrs[:priority]
    task.author = attrs[:author]
    task.assigned_to = attrs[:assigned_to]
    task.organization = globex
  end
end

puts "Seeded:"
puts "  Organizations: #{Organization.count}"
puts "  Users: #{User.unscoped.count}"
puts "  Tasks: #{Task.unscoped.count}"
