# Create test data for development
puts "Creating test data..."

# Create organizations
org1 = Organization.find_or_create_by!(name: "Acme Corporation") do |org|
  org.email = "admin@acme.com"
  org.plan = "premium"
end

org2 = Organization.find_or_create_by!(name: "TechStart Inc") do |org|
  org.email = "admin@techstart.com"
  org.plan = "free"
end

# Create admin users
admin1 = User.find_or_create_by!(email: "admin@acme.com") do |user|
  user.first_name = "John"
  user.last_name = "Admin"
  user.password = "password123"
  user.password_confirmation = "password123"
  user.role = "admin"
  user.organization = org1
end

admin2 = User.find_or_create_by!(email: "admin@techstart.com") do |user|
  user.first_name = "Sarah"
  user.last_name = "Manager"
  user.password = "password123"
  user.password_confirmation = "password123"
  user.role = "admin"
  user.organization = org2
end

# Create employee users
employee1 = User.find_or_create_by!(email: "employee1@acme.com") do |user|
  user.first_name = "Alice"
  user.last_name = "Developer"
  user.password = "password123"
  user.password_confirmation = "password123"
  user.role = "employee"
  user.organization = org1
end

employee2 = User.find_or_create_by!(email: "employee2@acme.com") do |user|
  user.first_name = "Bob"
  user.last_name = "Designer"
  user.password = "password123"
  user.password_confirmation = "password123"
  user.role = "employee"
  user.organization = org1
end

employee3 = User.find_or_create_by!(email: "employee3@techstart.com") do |user|
  user.first_name = "Charlie"
  user.last_name = "Engineer"
  user.password = "password123"
  user.password_confirmation = "password123"
  user.role = "employee"
  user.organization = org2
end

# Create projects
project1 = Project.find_or_create_by!(name: "Website Redesign", organization: org1) do |project|
  project.description = "Complete redesign of the company website"
end

project2 = Project.find_or_create_by!(name: "Mobile App Development", organization: org1) do |project|
  project.description = "Develop a new mobile application for iOS and Android"
end

project3 = Project.find_or_create_by!(name: "Marketing Campaign", organization: org2) do |project|
  project.description = "Q1 marketing campaign planning and execution"
end

# Assign users to projects
ProjectAssignment.find_or_create_by!(user: employee1, project: project1)
ProjectAssignment.find_or_create_by!(user: employee1, project: project2)
ProjectAssignment.find_or_create_by!(user: employee2, project: project1)
ProjectAssignment.find_or_create_by!(user: employee3, project: project3)

puts "Test data created successfully!"
puts "Admin accounts:"
puts "  - admin@acme.com / password123 (Acme Corporation)"
puts "  - admin@techstart.com / password123 (TechStart Inc)"
puts "Employee accounts:"
puts "  - employee1@acme.com / password123 (Acme Corporation)"
puts "  - employee2@acme.com / password123 (Acme Corporation)"
puts "  - employee3@techstart.com / password123 (TechStart Inc)"
